import Foundation
import CoreLocation
import MapKit

struct AlarmRegion: Codable {
    let center: CLLocationCoordinate2D
    let radiusMeters: Double

    var radiusKm: Double { radiusMeters / 1000 }

    enum CodingKeys: String, CodingKey {
        case latitude, longitude, radiusMeters
    }

    init(center: CLLocationCoordinate2D, radiusMeters: Double) {
        self.center = center
        self.radiusMeters = radiusMeters
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let lat = try c.decode(Double.self, forKey: .latitude)
        let lon = try c.decode(Double.self, forKey: .longitude)
        center = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        radiusMeters = try c.decode(Double.self, forKey: .radiusMeters)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(center.latitude, forKey: .latitude)
        try c.encode(center.longitude, forKey: .longitude)
        try c.encode(radiusMeters, forKey: .radiusMeters)
    }
}
