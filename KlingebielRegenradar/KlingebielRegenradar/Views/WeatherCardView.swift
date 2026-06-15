import SwiftUI

struct WeatherCardView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if state.isLoadingWeather {
                Text("Lade Wetterdaten…")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "#7E94B5"))
            } else if let w = state.weather {
                let info = WeatherCodeInfo.info(for: w.current.weatherCode)
                if let place = state.weatherPlaceName {
                    Text(place)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color(hex: "#7E94B5"))
                        .padding(.bottom, 8)
                }
                HStack(spacing: 14) {
                    Text(info.icon).font(.system(size: 38))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(Int(w.current.temperature2m.rounded()))°C")
                            .font(.system(size: 32, weight: .bold))
                        Text(info.description.uppercased())
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Color(hex: "#7E94B5"))
                    }
                }
                .padding(.bottom, 12)

                HStack(spacing: 8) {
                    statBox(label: "Wind", value: "\(Int(w.current.windSpeed10m.rounded()))", unit: "km/h")
                    statBox(label: "Feuchte", value: "\(Int(w.current.relativeHumidity2m.rounded()))", unit: "%")
                    statBox(label: "Gefühlt", value: "\(Int(w.current.apparentTemperature.rounded()))", unit: "°C")
                }
            } else if let error = state.weatherError {
                Text("Fehler: \(error)")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#FF5D5D"))
            } else {
                Text("Tippe auf die Karte, um die aktuellen Wetterdaten für diesen Ort anzuzeigen.")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "#7E94B5"))
                    .lineSpacing(4)
            }
        }
    }

    @ViewBuilder
    private func statBox(label: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(Color(hex: "#7E94B5"))
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value).font(.system(size: 16, weight: .semibold))
                Text(unit).font(.system(size: 11)).foregroundColor(Color(hex: "#7E94B5"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color(hex: "#0B1320"))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: "#233452"), lineWidth: 1))
    }
}
