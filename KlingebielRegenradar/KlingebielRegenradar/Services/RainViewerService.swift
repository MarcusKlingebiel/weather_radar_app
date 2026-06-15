import Foundation

class RainViewerService: ObservableObject {
    static let apiURL = URL(string: "https://api.rainviewer.com/public/weather-maps.json")!

    @Published var frames: [RadarFrame] = []
    @Published var tileHost: String = ""
    @Published var lastUpdate: Date?
    @Published var error: String?

    private let trimLatest = 1

    func tileURL(for frame: RadarFrame, z: Int, x: Int, y: Int) -> URL? {
        URL(string: "\(tileHost)\(frame.path)/256/\(z)/\(x)/\(y)/2/1_1.png")
    }

    @MainActor
    func fetchFrames() async {
        do {
            let (data, response) = try await URLSession.shared.data(from: Self.apiURL)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                self.error = "Server-Fehler"
                return
            }
            let result = try JSONDecoder().decode(RadarApiResponse.self, from: data)
            var allFrames = result.radar.past
            if allFrames.count > trimLatest {
                allFrames = Array(allFrames.dropLast(trimLatest))
            }
            self.tileHost = result.host
            self.frames = allFrames
            self.lastUpdate = Date()
            self.error = nil
        } catch {
            self.error = error.localizedDescription
        }
    }
}
