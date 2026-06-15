import Foundation
import CoreLocation
import Combine
import UIKit

class AppState: ObservableObject {
    // Radar
    @Published var frames: [RadarFrame] = []
    @Published var tileHost: String = ""
    @Published var currentFrameIndex: Int = 0
    @Published var isPlaying = false
    @Published var radarOpacity: Double = 0.75
    @Published var radarVisible = true
    @Published var bordersVisible = true
    @Published var radarError: String?
    @Published var lastUpdate: Date?

    // Weather
    @Published var selectedCoordinate: CLLocationCoordinate2D?
    @Published var weather: WeatherResponse?
    @Published var weatherPlaceName: String?
    @Published var isLoadingWeather = false
    @Published var weatherError: String?

    // Alarm
    @Published var alarmRegion: AlarmRegion?
    @Published var isRainDetected = false
    @Published var alarmStatusText = "Keine Region definiert"
    @Published var showAlarmBanner = false
    @Published var notificationsEnabled = false
    @Published var alarmTriggeredOnce = false

    // UI
    @Published var settingsExpanded = false
    @Published var sidebarVisible = true

    private let rainViewer = RainViewerService()
    private let weatherService = WeatherService()
    private var playTimer: Timer?
    private let alarmKey = "regenradar-alarm-region"

    init() {
        loadAlarmRegion()
        Task { await initRadar() }
        Task {
            let enabled = await NotificationService.shared.checkCurrentStatus()
            await MainActor.run { self.notificationsEnabled = enabled }
        }
    }

    var currentFrame: RadarFrame? {
        guard !frames.isEmpty, currentFrameIndex < frames.count else { return nil }
        return frames[currentFrameIndex]
    }

    var latestFrameTime: Date? {
        guard let f = frames.last else { return nil }
        return Date(timeIntervalSince1970: f.time)
    }

    var totalDurationMinutes: Int {
        guard frames.count >= 2 else { return 0 }
        return Int((frames.last!.time - frames.first!.time) / 60)
    }

    @MainActor
    func initRadar() async {
        await rainViewer.fetchFrames()
        if !rainViewer.frames.isEmpty {
            self.frames = rainViewer.frames
            self.tileHost = rainViewer.tileHost
            self.lastUpdate = rainViewer.lastUpdate
            self.currentFrameIndex = rainViewer.frames.count - 1
            self.radarError = rainViewer.error
        }
    }

    func togglePlay() {
        isPlaying.toggle()
        if isPlaying {
            playTimer = Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { [weak self] _ in
                guard let self = self, !self.frames.isEmpty else { return }
                let next = (self.currentFrameIndex + 1) % self.frames.count
                DispatchQueue.main.async { self.currentFrameIndex = next }
            }
        } else {
            playTimer?.invalidate()
            playTimer = nil
        }
    }

    func frameLabel(for index: Int) -> String {
        guard !frames.isEmpty else { return "" }
        let diffMin = Int((frames.last!.time - frames[index].time) / 60)
        if diffMin <= 0 { return "jetzt" }
        let h = diffMin / 60, m = diffMin % 60
        if h == 0 { return "-\(m) min" }
        return m > 0 ? "-\(h) h \(m) min" : "-\(h) h"
    }

    // Weather
    @MainActor
    func fetchWeather(at coordinate: CLLocationCoordinate2D) async {
        selectedCoordinate = coordinate
        isLoadingWeather = true
        weatherError = nil
        await weatherService.fetch(lat: coordinate.latitude, lon: coordinate.longitude)
        self.weather = weatherService.weather
        self.weatherPlaceName = weatherService.placeName
        self.isLoadingWeather = false
        self.weatherError = weatherService.error
    }

    // Alarm
    func setAlarmRegion(_ region: AlarmRegion) {
        alarmRegion = region
        saveAlarmRegion()
        isRainDetected = false
        alarmTriggeredOnce = false
        alarmStatusText = "Region gespeichert. Prüfe…"
    }

    func clearAlarmRegion() {
        alarmRegion = nil
        saveAlarmRegion()
        isRainDetected = false
        showAlarmBanner = false
        alarmStatusText = "Keine Region definiert"
    }

    func checkRainInRegion() async {
        guard let region = alarmRegion, let frame = frames.last, !tileHost.isEmpty else { return }
        let center = region.center
        let spanKm = region.radiusKm * 2
        let zoom: Int
        if spanKm > 600 { zoom = 4 }
        else if spanKm > 300 { zoom = 5 }
        else if spanKm > 120 { zoom = 6 }
        else { zoom = 7 }

        let urlStr = "\(tileHost)\(frame.path)/256/\(zoom)/\(String(format: "%.4f", center.latitude))/\(String(format: "%.4f", center.longitude))/2/1_0.png"
        guard let url = URL(string: urlStr) else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let hasRain = analyzeImageForRain(data: data)
            await MainActor.run {
                if hasRain {
                    isRainDetected = true
                    alarmStatusText = "Niederschlag in der Region erkannt!"
                    showAlarmBanner = true
                    if !alarmTriggeredOnce {
                        alarmTriggeredOnce = true
                        if notificationsEnabled {
                            NotificationService.shared.sendRainAlert()
                        }
                    }
                } else {
                    isRainDetected = false
                    alarmStatusText = "Kein Niederschlag in der Region"
                    showAlarmBanner = false
                    alarmTriggeredOnce = false
                }
            }
        } catch {}
    }

    private func analyzeImageForRain(data: Data) -> Bool {
        guard let uiImage = UIImage(data: data),
              let cgImage = uiImage.cgImage else { return false }
        let w = cgImage.width, h = cgImage.height
        guard w > 0, h > 0 else { return false }
        guard let context = CGContext(data: nil, width: w, height: h,
                                      bitsPerComponent: 8, bytesPerRow: w * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let rawData = context.data else { return false }
        let pixels = rawData.bindMemory(to: UInt8.self, capacity: w * h * 4)
        let cx = w / 2, cy = h / 2
        let radius = Double(min(w, h)) * 0.35
        var rain = 0, total = 0
        for y in stride(from: 0, to: h, by: 2) {
            for x in stride(from: 0, to: w, by: 2) {
                let dx = Double(x - cx), dy = Double(y - cy)
                guard sqrt(dx*dx + dy*dy) <= radius else { continue }
                let idx = (y * w + x) * 4
                let alpha = pixels[idx + 3]
                total += 1
                if alpha > 40 { rain += 1 }
            }
        }
        return total > 0 && Double(rain) / Double(total) > 0.01
    }

    private func saveAlarmRegion() {
        if let region = alarmRegion, let data = try? JSONEncoder().encode(region) {
            UserDefaults.standard.set(data, forKey: alarmKey)
        } else {
            UserDefaults.standard.removeObject(forKey: alarmKey)
        }
    }

    private func loadAlarmRegion() {
        guard let data = UserDefaults.standard.data(forKey: alarmKey),
              let region = try? JSONDecoder().decode(AlarmRegion.self, from: data) else { return }
        alarmRegion = region
        alarmStatusText = "Region geladen. Prüfe…"
    }

    func requestNotifications() async {
        let granted = await NotificationService.shared.requestPermission()
        await MainActor.run { notificationsEnabled = granted }
    }
}
