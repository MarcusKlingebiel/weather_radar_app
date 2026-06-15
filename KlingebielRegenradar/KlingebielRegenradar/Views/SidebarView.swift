import SwiftUI

extension Notification.Name {
    static let jumpToRegion = Notification.Name("jumpToRegion")
}

struct SidebarView: View {
    @EnvironmentObject var state: AppState
    @Binding var drawingMode: Bool
    @Binding var pendingRadiusKm: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    (Text("Klingebiel ") + Text("Regenradar").bold())
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(hex: "#DCE6F2"))
                    Text("Live via RainViewer · DWD")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(hex: "#7E94B5"))
                }
                Spacer()
                Button(action: { withAnimation { state.sidebarVisible = false } }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11))
                        .foregroundColor(Color(hex: "#7E94B5"))
                        .frame(width: 28, height: 28)
                        .background(Color(hex: "#0B1320"))
                        .clipShape(Circle())
                }
            }
            .padding(14)
            .background(Color.white.opacity(0.03))

            Divider().background(Color(hex: "#233452"))

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {

                    // Status
                    if let updated = state.lastUpdate {
                        Text("Letztes Update: \(updated, style: .time)")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Color(hex: "#39FF88"))
                    }
                    if let err = state.radarError {
                        Text(err)
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "#FF5D5D"))
                    }

                    dividerLine

                    // Weather
                    sectionHeader("Wetter vor Ort")
                    WeatherCardView()

                    dividerLine

                    // Settings toggle
                    Button(action: { withAnimation { state.settingsExpanded.toggle() } }) {
                        HStack {
                            sectionHeader("Einstellungen")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10))
                                .foregroundColor(Color(hex: "#7E94B5"))
                                .rotationEffect(.degrees(state.settingsExpanded ? 90 : 0))
                                .animation(.easeInOut(duration: 0.2), value: state.settingsExpanded)
                        }
                    }

                    if state.settingsExpanded {

                        // Legend
                        sectionHeader("Niederschlagsintensität")
                        LegendView()

                        dividerLine

                        // Layers
                        sectionHeader("Kartenebenen")
                        Toggle("Radar-Komposit", isOn: $state.radarVisible)
                            .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#39FF88")))
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#DCE6F2"))

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Radar-Deckkraft")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(Color(hex: "#7E94B5"))
                                Spacer()
                                Text("\(Int(state.radarOpacity * 100))%")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(Color(hex: "#39FF88"))
                            }
                            Slider(value: $state.radarOpacity, in: 0.2...1.0, step: 0.05)
                                .accentColor(Color(hex: "#39FF88"))
                        }

                        dividerLine

                        // Region quick-jump
                        sectionHeader("Region")
                        HStack(spacing: 8) {
                            quickRegionBtn("🇩🇪 Deutschland") {
                                NotificationCenter.default.post(name: .jumpToRegion,
                                    object: (51.2, 10.4, 6.0))
                            }
                            quickRegionBtn("🇺🇸 USA") {
                                NotificationCenter.default.post(name: .jumpToRegion,
                                    object: (39.8, -98.6, 4.0))
                            }
                        }

                        dividerLine

                        // Alarm
                        AlarmSectionView(drawingMode: $drawingMode, pendingRadiusKm: $pendingRadiusKm)
                    }
                }
                .padding(16)
            }
        }
        .background(Color(hex: "#142337"))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(Color(hex: "#233452"), lineWidth: 1))
        .shadow(color: .black.opacity(0.4), radius: 16, x: 0, y: 8)
    }

    private var dividerLine: some View {
        Divider().background(Color(hex: "#233452"))
    }

    @ViewBuilder
    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundColor(Color(hex: "#7E94B5"))
            .kerning(2)
    }

    @ViewBuilder
    private func quickRegionBtn(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(Color(hex: "#7E94B5"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color(hex: "#0B1320"))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(hex: "#233452"), lineWidth: 1))
        }
    }
}
