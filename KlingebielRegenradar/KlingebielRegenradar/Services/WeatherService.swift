import Foundation
import CoreLocation

class WeatherService: ObservableObject {
    @Published var weather: WeatherResponse?
    @Published var placeName: String?
    @Published var isLoading = false
    @Published var error: String?

    @MainActor
    func fetch(lat: Double, lon: Double) async {
        isLoading = true
        error = nil
        let urlStr = "https://api.open-meteo.com/v1/forecast?latitude=\(String(format: "%.4f", lat))&longitude=\(String(format: "%.4f", lon))&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&timezone=auto"
        guard let url = URL(string: urlStr) else { isLoading = false; return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            self.weather = try JSONDecoder().decode(WeatherResponse.self, from: data)
            isLoading = false
            await fetchPlaceName(lat: lat, lon: lon)
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    @MainActor
    private func fetchPlaceName(lat: Double, lon: Double) async {
        let urlStr = "https://geocoding-api.open-meteo.com/v1/reverse?latitude=\(String(format: "%.4f", lat))&longitude=\(String(format: "%.4f", lon))&language=de"
        guard let url = URL(string: urlStr) else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let results = json["results"] as? [[String: Any]],
               let first = results.first {
                let name = first["name"] as? String ?? ""
                let admin1 = first["admin1"] as? String ?? ""
                let parts = [name, admin1].filter { !$0.isEmpty }
                self.placeName = parts.joined(separator: ", ")
            }
        } catch {}
    }
}
