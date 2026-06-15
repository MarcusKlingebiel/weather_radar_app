import SwiftUI
import CoreLocation

struct AlarmSectionView: View {
    @EnvironmentObject var state: AppState
    @Binding var drawingMode: Bool
    @Binding var pendingRadiusKm: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Regen-Alarm")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(hex: "#7E94B5"))
                .textCase(.uppercase)
                .kerning(2)

            Text("Lang auf die Karte drücken, um eine Alarm-Region an dieser Stelle zu definieren.")
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "#7E94B5"))
                .lineSpacing(3)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Radius")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(hex: "#7E94B5"))
                    Spacer()
                    Text("\(Int(pendingRadiusKm)) km")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(hex: "#39FF88"))
                }
                Slider(value: $pendingRadiusKm, in: 5...150, step: 5)
                    .accentColor(Color(hex: "#39FF88"))
            }

            HStack(spacing: 8) {
                Button(action: {
                    Task { await state.requestNotifications() }
                }) {
                    Label(
                        state.notificationsEnabled ? "Push aktiv" : "Push aktivieren",
                        systemImage: state.notificationsEnabled ? "bell.fill" : "bell"
                    )
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(Color(hex: "#DCE6F2"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color(hex: "#0B1320"))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(hex: "#233452"), lineWidth: 1))
                }

                Button(action: { state.clearAlarmRegion() }) {
                    Text("Löschen")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(Color(hex: "#FF5D5D"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color(hex: "#0B1320"))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6)
                            .stroke(Color(hex: "#FF5D5D").opacity(0.5), lineWidth: 1))
                }
            }

            // Status box
            HStack(spacing: 8) {
                Circle()
                    .fill(state.isRainDetected ? Color(hex: "#FF5D5D") : Color(hex: "#7E94B5"))
                    .frame(width: 8, height: 8)
                Text(state.alarmStatusText)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(state.isRainDetected ? Color(hex: "#FF5D5D") : Color(hex: "#7E94B5"))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(hex: "#0B1320"))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8)
                .stroke(state.isRainDetected ? Color(hex: "#FF5D5D") : Color(hex: "#233452"), lineWidth: 1))
        }
    }
}
