import SwiftUI

/// Ridgewood YMCA Breakers brand colors — dark navy + bright cyan from the team logo
enum BreakersTheme {
    static let navy = Color(red: 0.106, green: 0.169, blue: 0.420)
    static let cyan = Color(red: 0.000, green: 0.682, blue: 0.937)
    static let darkCyan = Color(red: 0.000, green: 0.533, blue: 0.800)
    static let navyLight = Color(red: 0.106, green: 0.169, blue: 0.420).opacity(0.08)
    static let cyanLight = Color(red: 0.000, green: 0.682, blue: 0.937).opacity(0.10)

    static let headerGradient = LinearGradient(
        colors: [navy, Color(red: 0.08, green: 0.14, blue: 0.36)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let cardGradient = LinearGradient(
        colors: [navy.opacity(0.03), cyan.opacity(0.06)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}
