import SwiftUI
import SwiftData

struct CoachPortalView: View {
    @AppStorage("coachUnlocked") private var isUnlocked = false
    @State private var passwordInput = ""
    @State private var showingError = false

    private let coachPassword = "breakers2028"

    var body: some View {
        NavigationStack {
            if isUnlocked {
                CoachDashboardView(onLock: { isUnlocked = false })
            } else {
                coachLoginView
            }
        }
    }

    // MARK: - Login Screen

    private var coachLoginView: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer().frame(height: 40)

                // Branded header
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(BreakersTheme.navy)
                            .frame(width: 80, height: 80)
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(BreakersTheme.cyan)
                    }

                    Text("Coach Portal")
                        .font(.title.bold())
                        .foregroundStyle(BreakersTheme.navy)

                    Text("RIDGEWOOD YMCA BREAKERS")
                        .font(.caption.bold())
                        .tracking(1.5)
                        .foregroundStyle(BreakersTheme.cyan)

                    Text("Enter the coach password to view\nand manage swimmer feedback.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Password field
                VStack(spacing: 16) {
                    SecureField("Coach Password", text: $passwordInput)
                        .textFieldStyle(.roundedBorder)
                        .font(.title3)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    if showingError {
                        Text("Incorrect password. Try again.")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }

                    Button {
                        if passwordInput == coachPassword {
                            withAnimation { isUnlocked = true }
                            passwordInput = ""
                            showingError = false
                        } else {
                            showingError = true
                            passwordInput = ""
                        }
                    } label: {
                        HStack {
                            Image(systemName: "lock.open.fill")
                            Text("Unlock")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(passwordInput.isEmpty ? Color.gray.opacity(0.3) : BreakersTheme.navy)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(passwordInput.isEmpty)
                    .padding(.horizontal, 40)
                }

                Spacer()
            }
        }
        .navigationTitle("Coach Portal")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Coach Dashboard (after unlock)

struct CoachDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PracticeFeedbackEntry.submittedAt, order: .reverse) private var allFeedback: [PracticeFeedbackEntry]
    @State private var filterDate: Date? = nil
    @State private var showFlaggedOnly = false
    @State private var showUnreadOnly = false
    let onLock: () -> Void

    var unreadCount: Int { allFeedback.filter { !$0.isRead }.count }

    var filteredFeedback: [PracticeFeedbackEntry] {
        allFeedback.filter { fb in
            let matchesDate: Bool
            if let d = filterDate {
                matchesDate = fb.date == Calendar.current.startOfDay(for: d)
            } else { matchesDate = true }
            let matchesFlag = !showFlaggedOnly || fb.isFlagged
            let matchesUnread = !showUnreadOnly || !fb.isRead
            return matchesDate && matchesFlag && matchesUnread
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Stats bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    StatBubble(label: "Total", value: "\(allFeedback.count)", color: BreakersTheme.navy)
                    StatBubble(label: "Unread", value: "\(unreadCount)", color: unreadCount > 0 ? .red : .green)
                    StatBubble(label: "Anonymous", value: "\(allFeedback.filter { $0.isAnonymous }.count)", color: BreakersTheme.cyan)
                    StatBubble(label: "Named", value: "\(allFeedback.filter { !$0.isAnonymous }.count)", color: BreakersTheme.darkCyan)
                    StatBubble(label: "Flagged", value: "\(allFeedback.filter { $0.isFlagged }.count)", color: .orange)
                }
                .padding(.horizontal).padding(.vertical, 10)
            }
            .background(BreakersTheme.navyLight)

            // Filter toggles
            HStack(spacing: 12) {
                Toggle("Unread", isOn: $showUnreadOnly).toggleStyle(.button).tint(BreakersTheme.navy).font(.caption)
                Toggle("Flagged", isOn: $showFlaggedOnly).toggleStyle(.button).tint(.orange).font(.caption)
                Spacer()
            }
            .padding(.horizontal).padding(.vertical, 8)

            // Feedback list
            if filteredFeedback.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray").font(.system(size: 40)).foregroundStyle(BreakersTheme.cyan.opacity(0.5))
                    Text(allFeedback.isEmpty ? "No feedback submitted yet." : "No feedback matches your filters.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredFeedback) { entry in
                        CoachFeedbackRow(entry: entry)
                            .onTapGesture { entry.isRead = true }
                    }
                    .onDelete { offsets in
                        for i in offsets { modelContext.delete(filteredFeedback[i]) }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Coach Dashboard")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { for fb in allFeedback { fb.isRead = true } } label: {
                        Label("Mark All Read", systemImage: "envelope.open")
                    }
                    Divider()
                    Button(role: .destructive) { onLock() } label: {
                        Label("Lock Portal", systemImage: "lock.fill")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
    }
}

struct StatBubble: View {
    let label: String; let value: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title3.bold()).foregroundStyle(color)
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
    }
}

struct CoachFeedbackRow: View {
    @Bindable var entry: PracticeFeedbackEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack {
                Circle().fill(entry.isRead ? Color.clear : BreakersTheme.cyan).frame(width: 8, height: 8)
                Image(systemName: entry.isAnonymous ? "eye.slash.fill" : "person.fill").font(.caption2)
                    .foregroundStyle(entry.isAnonymous ? BreakersTheme.cyan : BreakersTheme.navy)
                Text(entry.displayAuthor).font(.caption.bold()).foregroundStyle(BreakersTheme.navy)
                Spacer()
                Text(entry.formattedDate).font(.caption2).foregroundStyle(.secondary)
            }

            // Ratings
            HStack(spacing: 10) {
                MiniDot(label: "Diff", value: entry.difficultyRating, color: .red)
                MiniDot(label: "Team", value: entry.teammatesRating, color: BreakersTheme.cyan)
                MiniDot(label: "Coach", value: entry.coachFeedbackRating, color: BreakersTheme.darkCyan)
                MiniDot(label: "Effort", value: entry.effortRating, color: BreakersTheme.navy)
            }

            // Comment
            if !entry.additionalComments.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Comment:").font(.caption2.bold()).foregroundStyle(BreakersTheme.navy)
                    Text(entry.additionalComments).font(.caption).foregroundStyle(.secondary)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(BreakersTheme.navyLight)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            // Actions
            HStack {
                Button { entry.isRead.toggle() } label: {
                    Label(entry.isRead ? "Unread" : "Read", systemImage: entry.isRead ? "envelope.fill" : "envelope.open")
                        .font(.caption2)
                }.buttonStyle(.bordered).controlSize(.small).tint(BreakersTheme.navy)

                Button { entry.isFlagged.toggle() } label: {
                    Label(entry.isFlagged ? "Unflag" : "Flag", systemImage: entry.isFlagged ? "flag.fill" : "flag")
                        .font(.caption2)
                }.buttonStyle(.bordered).controlSize(.small).tint(entry.isFlagged ? .orange : .gray)

                Spacer()

                Text(entry.formattedSubmitTime).font(.system(size: 9)).foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
        .opacity(entry.isRead ? 0.75 : 1.0)
    }
}

struct MiniDot: View {
    let label: String; let value: Int; let color: Color
    var body: some View {
        VStack(spacing: 2) {
            Text("\(value)").font(.caption.bold()).foregroundStyle(.white)
                .frame(width: 22, height: 22).background(color).clipShape(Circle())
            Text(label).font(.system(size: 9)).foregroundStyle(.secondary)
        }
    }
}
