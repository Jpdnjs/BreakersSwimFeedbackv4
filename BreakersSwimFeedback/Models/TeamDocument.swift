import Foundation
import SwiftData

@Model
final class TeamDocument {
    var title: String
    var category: String
    var dateAdded: Date
    var fileData: Data?
    var fileName: String
    var fileType: String
    var notes: String

    init(title: String, category: String = "General", fileName: String = "", fileType: String = "pdf", fileData: Data? = nil, notes: String = "") {
        self.title = title; self.category = category; self.dateAdded = Date()
        self.fileName = fileName; self.fileType = fileType; self.fileData = fileData; self.notes = notes
    }

    var formattedDate: String { let f = DateFormatter(); f.dateStyle = .medium; return f.string(from: dateAdded) }
    var iconName: String {
        switch fileType { case "pdf": return "doc.richtext"; case "image": return "photo"; default: return "doc.text" }
    }
    static let categories = ["Team Rules", "Expectations", "Code of Conduct", "Practice Standards", "Meet Expectations", "Safety", "General"]
}
