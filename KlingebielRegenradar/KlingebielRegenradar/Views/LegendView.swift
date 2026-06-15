import SwiftUI

struct LegendView: View {
    private let entries: [(String, String)] = [
        ("#5BD9F2", "leicht (0,1–1 mm/h)"),
        ("#3D8BF0", "mäßig (1–4 mm/h)"),
        ("#3DD15B", "stark (4–10 mm/h)"),
        ("#F2C53D", "sehr stark (10–25 mm/h)"),
        ("#F2823D", "extrem (25–50 mm/h)"),
        ("#FF5D5D", "Unwetter (>50 mm/h)")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(entries, id: \.1) { hex, label in
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: hex))
                        .frame(width: 28, height: 12)
                    Text(label)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color(hex: "#DCE6F2"))
                }
            }
        }
    }
}
