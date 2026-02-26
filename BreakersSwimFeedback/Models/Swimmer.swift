import Foundation
import SwiftData

@Model
final class Swimmer {
    var name: String
    var ageGroup: String
    var primaryStroke: String
    var secondaryStroke: String?
    var joinedDate: Date
    var notes: String

    init(name: String, ageGroup: AgeGroup = .freshman, primaryStroke: StrokeGroup = .freestyle, secondaryStroke: StrokeGroup? = nil, notes: String = "") {
        self.name = name
        self.ageGroup = ageGroup.rawValue
        self.primaryStroke = primaryStroke.rawValue
        self.secondaryStroke = secondaryStroke?.rawValue
        self.joinedDate = Date()
        self.notes = notes
    }

    var primaryStrokeEnum: StrokeGroup { StrokeGroup(rawValue: primaryStroke) ?? .freestyle }
    var secondaryStrokeEnum: StrokeGroup? { guard let s = secondaryStroke else { return nil }; return StrokeGroup(rawValue: s) }
}
