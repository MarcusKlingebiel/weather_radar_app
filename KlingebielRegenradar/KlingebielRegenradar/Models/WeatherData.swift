import Foundation

struct WeatherResponse: Decodable {
    let current: CurrentWeather
    let timezoneAbbreviation: String?

    enum CodingKeys: String, CodingKey {
        case current
        case timezoneAbbreviation = "timezone_abbreviation"
    }
}

struct CurrentWeather: Decodable {
    let time: String
    let temperature2m: Double
    let relativeHumidity2m: Double
    let apparentTemperature: Double
    let weatherCode: Int
    let windSpeed10m: Double

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2m = "temperature_2m"
        case relativeHumidity2m = "relative_humidity_2m"
        case apparentTemperature = "apparent_temperature"
        case weatherCode = "weather_code"
        case windSpeed10m = "wind_speed_10m"
    }
}

struct WeatherCodeInfo {
    let icon: String
    let description: String

    static func info(for code: Int) -> WeatherCodeInfo {
        switch code {
        case 0: return WeatherCodeInfo(icon: "☀️", description: "Klar")
        case 1: return WeatherCodeInfo(icon: "🌤️", description: "Überwiegend klar")
        case 2: return WeatherCodeInfo(icon: "⛅", description: "Teilweise bewölkt")
        case 3: return WeatherCodeInfo(icon: "☁️", description: "Bewölkt")
        case 45, 48: return WeatherCodeInfo(icon: "🌫️", description: "Nebel")
        case 51, 53: return WeatherCodeInfo(icon: "🌦️", description: "Sprühregen")
        case 55: return WeatherCodeInfo(icon: "🌧️", description: "Starker Sprühregen")
        case 61: return WeatherCodeInfo(icon: "🌦️", description: "Leichter Regen")
        case 63: return WeatherCodeInfo(icon: "🌧️", description: "Regen")
        case 65: return WeatherCodeInfo(icon: "🌧️", description: "Starker Regen")
        case 71: return WeatherCodeInfo(icon: "🌨️", description: "Leichter Schneefall")
        case 73: return WeatherCodeInfo(icon: "🌨️", description: "Schneefall")
        case 75: return WeatherCodeInfo(icon: "❄️", description: "Starker Schneefall")
        case 80: return WeatherCodeInfo(icon: "🌦️", description: "Regenschauer")
        case 81, 82: return WeatherCodeInfo(icon: "🌧️", description: "Starke Regenschauer")
        case 95: return WeatherCodeInfo(icon: "⛈️", description: "Gewitter")
        case 96, 99: return WeatherCodeInfo(icon: "⛈️", description: "Gewitter mit Hagel")
        default: return WeatherCodeInfo(icon: "🌡️", description: "Unbekannt")
        }
    }
}
