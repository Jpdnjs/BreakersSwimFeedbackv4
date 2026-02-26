import Foundation

enum StrokeGroup: String, Codable, CaseIterable, Identifiable {
    case freestyle = "Freestyle"
    case backstroke = "Backstroke"
    case breaststroke = "Breaststroke"
    case butterfly = "Butterfly"
    case im = "IM"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .freestyle: return "figure.pool.swim"
        case .backstroke: return "arrow.uturn.backward"
        case .breaststroke: return "hands.clap"
        case .butterfly: return "bird"
        case .im: return "star.fill"
        }
    }
}

enum AgeGroup: String, Codable, CaseIterable, Identifiable {
    case freshman = "Freshman"
    case sophomore = "Sophomore"
    case junior = "Junior"
    case senior = "Senior"
    var id: String { rawValue }
}
