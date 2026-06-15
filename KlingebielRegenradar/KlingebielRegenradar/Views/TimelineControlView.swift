import SwiftUI

struct TimelineControlView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        HStack(spacing: 10) {
            Button(action: { state.togglePlay() }) {
                Image(systemName: state.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(hex: "#39FF88"))
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "#1F6E45"))
                    .clipShape(Circle())
            }

            VStack(spacing: 4) {
                Slider(value: Binding(
                    get: { Double(state.currentFrameIndex) },
                    set: { state.currentFrameIndex = Int($0) }
                ), in: 0...Double(max(1, state.frames.count - 1)), step: 1)
                .accentColor(Color(hex: "#39FF88"))

                HStack {
                    Text(state.totalDurationMinutes > 0 ? "-\(state.totalDurationMinutes / 60) h" : "-2 h")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(hex: "#7E94B5"))
                    Spacer()
                    Text(state.currentFrameIndex == state.frames.count - 1 ? "jetzt" : state.frameLabel(for: state.currentFrameIndex))
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(hex: "#39FF88"))
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .environment(\.colorScheme, .dark)
    }
}
