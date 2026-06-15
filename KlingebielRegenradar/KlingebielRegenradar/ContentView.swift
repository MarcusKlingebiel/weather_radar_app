import SwiftUI
import CoreLocation
import Combine

// MARK: - Color hex helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @State private var tappedCoordinate: CLLocationCoordinate2D?
    @State private var drawnAlarmRegion: AlarmRegion?
    @State private var drawingMode = false
    @State private var pendingRadiusKm: Double = 30

    var body: some View {
        ZStack(alignment: .topLeading) {
            RadarMapView(
                tappedCoordinate: $tappedCoordinate,
                drawnAlarmRegion: $drawnAlarmRegion,
                drawingMode: $drawingMode,
                pendingAlarmRadiusKm: $pendingRadiusKm
            )
            .ignoresSafeArea()
            .onChange(of: tappedCoordinate) { coord in
                guard let coord else { return }
                Task { await state.fetchWeather(at: coord) }
            }
            .onChange(of: drawnAlarmRegion) { region in
                guard let region else { return }
                state.setAlarmRegion(region)
                Task { await state.checkRainInRegion() }
            }
            .onChange(of: state.currentFrameIndex) { _ in
                Task { await state.checkRainInRegion() }
            }

            // Sidebar
            if state.sidebarVisible {
                SidebarView(drawingMode: $drawingMode, pendingRadiusKm: $pendingRadiusKm)
                    .frame(width: min(300, UIScreen.main.bounds.width - 32))
                    .frame(maxHeight: UIScreen.main.bounds.height * 0.78)
                    .padding(.top, 12)
                    .padding(.leading, 12)
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }

            // Sidebar toggle when hidden
            if !state.sidebarVisible {
                Button(action: { withAnimation { state.sidebarVisible = true } }) {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "#39FF88"))
                        .frame(width: 40, height: 40)
                        .background(Color(hex: "#142337"))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(hex: "#233452"), lineWidth: 1))
                }
                .padding(.top, 12)
                .padding(.leading, 12)
            }

            // Timeline top-right
            VStack {
                TimelineControlView()
                    .frame(maxWidth: 220)
                    .padding(.top, 12)
                    .padding(.trailing, 12)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)

            // Rain alarm banner
            if state.showAlarmBanner {
                alarmBanner
                    .padding(.horizontal, 16)
                    .padding(.top, 70)
                    .zIndex(20)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color(hex: "#0B1320"))
        .preferredColorScheme(.dark)
        .task { await state.initRadar() }
        .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
            Task { await state.initRadar() }
        }
    }

    var alarmBanner: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: "#FF5D5D"))
                .frame(width: 8, height: 8)
            Text("Niederschlag in der überwachten Region erkannt!")
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(Color(hex: "#FF5D5D"))
                .lineLimit(2)
            Spacer()
            Button("✕") { withAnimation { state.showAlarmBanner = false } }
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(Color(hex: "#FF5D5D"))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .overlay(RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(hex: "#FF5D5D"), lineWidth: 1))
        }
        .padding(14)
        .background(Color(hex: "#FF5D5D").opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10)
            .stroke(Color(hex: "#FF5D5D"), lineWidth: 1))
    }
}
