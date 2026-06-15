import Foundation

struct RadarApiResponse: Decodable {
    let host: String
    let radar: RadarData
}

struct RadarData: Decodable {
    let past: [RadarFrame]
}

struct RadarFrame: Decodable, Identifiable, Equatable {
    let time: TimeInterval
    let path: String
    var id: String { path }
}
