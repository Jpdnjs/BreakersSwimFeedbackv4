import Foundation
import SwiftData

@Model
final class PracticeFeedbackEntry {
    var date: Date
    var isAnonymous: Bool
    var authorName: String
    var difficultyRating: Int
    var teammatesRating: Int
    var coachFeedbackRating: Int
    var effortRating: Int
    var additionalComments: String
    var isRead: Bool
    var isFlagged: Bool
    var submittedAt: Date

    init(date: Date = Date(), isAnonymous: Bool = true, authorName: String = "",
         difficultyRating: Int = 3, teammatesRating: Int = 3, coachFeedbackRating: Int = 3,
         effortRating: Int = 3, additionalComments: String = "", isRead: Bool = false, isFlagged: Bool = false) {
        self.date = Calendar.current.startOfDay(for: date)
        self.isAnonymous = isAnonymous
        self.authorName = isAnonymous ? "" : authorName
        self.difficultyRating = difficultyRating
        self.teammatesRating = teammatesRating
        self.coachFeedbackRating = coachFeedbackRating
        self.effortRating = effortRating
        self.additionalComments = additionalComments
        self.isRead = isRead; self.isFlagged = isFlagged; self.submittedAt = Date()
    }

    var displayAuthor: String { isAnonymous ? "Anonymous" : authorName }
    var formattedDate: String { let f = DateFormatter(); f.dateStyle = .medium; return f.string(from: date) }
    var formattedSubmitTime: String { let f = DateFormatter(); f.dateStyle = .short; f.timeStyle = .short; return f.string(from: submittedAt) }

    static func difficultyLabel(_ r: Int) -> String {
        switch r { case 1: return "Very Easy"; case 2: return "Easy"; case 3: return "Moderate"; case 4: return "Hard"; case 5: return "Very Hard"; default: return "Moderate" }
    }
    static func teammatesLabel(_ r: Int) -> String {
        switch r { case 1: return "Not Supportive"; case 2: return "Somewhat Supportive"; case 3: return "Supportive"; case 4: return "Very Supportive"; case 5: return "Incredibly Supportive"; default: return "Supportive" }
    }
    static func coachLabel(_ r: Int) -> String {
        switch r { case 1: return "Not Helpful"; case 2: return "Somewhat Helpful"; case 3: return "Helpful"; case 4: return "Very Helpful"; case 5: return "Extremely Helpful"; default: return "Helpful" }
    }
    static func effortLabel(_ r: Int) -> String {
        switch r { case 1: return "Minimal Effort"; case 2: return "Some Effort"; case 3: return "Good Effort"; case 4: return "Strong Effort"; case 5: return "Maximum Effort"; default: return "Good Effort" }
    }
}
