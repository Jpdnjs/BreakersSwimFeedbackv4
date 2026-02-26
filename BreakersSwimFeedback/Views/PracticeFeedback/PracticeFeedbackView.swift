import SwiftUI
import SwiftData

struct PracticeFeedbackView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PracticeFeedbackEntry.submittedAt, order: .reverse) private var allFeedback: [PracticeFeedbackEntry]
    @State private var selectedDate = Calendar.current.startOfDay(for: Date())
    @State private var showingForm = false
    @State private var showCalendar = false
    @State private var showThankYou = false

    private var feedbackForDate: [PracticeFeedbackEntry] {
        allFeedback.filter { $0.date == selectedDate }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: 0) {
                        // Branded header
                        brandedHeader

                        VStack(spacing: 20) {
                            // Date navigation
                            dateNavigationBar

                            // Calendar picker (collapsible)
                            if showCalendar {
                                DatePicker("", selection: $selectedDate, displayedComponents: .date)
                                    .datePickerStyle(.graphical)
                                    .tint(BreakersTheme.cyan)
                                    .padding(.horizontal)
                                    .onChange(of: selectedDate) { _, newVal in
                                        selectedDate = Calendar.current.startOfDay(for: newVal)
                                        withAnimation { showCalendar = false }
                                    }
                            }

                            // Summary card
                            if !feedbackForDate.isEmpty {
                                summaryCard
                            }

                            // ══════════════════════════════════════
                            // SUBMIT PRACTICE FEEDBACK BUTTON
                            // ══════════════════════════════════════
                            Button {
                                showingForm = true
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                    Text("Submit Practice Feedback")
                                        .font(.headline.bold())
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(BreakersTheme.navy)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .shadow(color: BreakersTheme.navy.opacity(0.3), radius: 6, y: 3)
                            }
                            .padding(.horizontal)

                            // Existing feedback entries
                            if feedbackForDate.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "bubble.left.and.bubble.right")
                                        .font(.system(size: 36))
                                        .foregroundStyle(BreakersTheme.cyan.opacity(0.4))
                                    Text("No feedback for this date yet.")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Text("Tap the button above to submit feedback!")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.top, 30)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(feedbackForDate) { entry in
                                        FeedbackEntryCard(entry: entry)
                                    }
                                }
                                .padding(.horizontal)
                            }

                            Spacer(minLength: 30)
                        }
                    }
                }

                // Thank-you overlay
                if showThankYou {
                    ThankYouOverlay(isShowing: $showThankYou)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingForm) {
                FeedbackFormView(selectedDate: selectedDate) {
                    withAnimation { showThankYou = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation { showThankYou = false }
                    }
                }
            }
        }
    }

    // MARK: - Branded Header

    private var brandedHeader: some View {
        ZStack(alignment: .bottom) {
            BreakersTheme.headerGradient
                .frame(height: 140)

            WaveShape()
                .fill(Color(.systemBackground))
                .frame(height: 30)

            VStack(spacing: 6) {
                Text("RIDGEWOOD YMCA")
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundStyle(BreakersTheme.cyan)

                Text("BREAKERS")
                    .font(.title.bold())
                    .foregroundStyle(.white)

                Text("HS DEV PRACTICE GROUP")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.5)
                    .padding(.horizontal, 12).padding(.vertical, 3)
                    .background(BreakersTheme.cyan.opacity(0.3))
                    .clipShape(Capsule())
                    .foregroundStyle(BreakersTheme.cyan)
            }
            .padding(.bottom, 36)
        }
    }

    // MARK: - Date Navigation

    private var dateNavigationBar: some View {
        VStack(spacing: 8) {
            HStack {
                Button { changeDate(by: -1) } label: {
                    Image(systemName: "chevron.left.circle.fill")
                        .font(.title2).foregroundStyle(BreakersTheme.navy)
                }

                Spacer()

                VStack(spacing: 2) {
                    Text(selectedDate.formatted(.dateTime.weekday(.wide)))
                        .font(.caption).foregroundStyle(BreakersTheme.cyan)
                    Text(selectedDate.formatted(.dateTime.month(.wide).day().year()))
                        .font(.headline).foregroundStyle(BreakersTheme.navy)
                }

                Spacer()

                Button { changeDate(by: 1) } label: {
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.title2).foregroundStyle(BreakersTheme.navy)
                }
            }
            .padding(.horizontal)

            HStack(spacing: 16) {
                Button { withAnimation { showCalendar.toggle() } } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                        Text(showCalendar ? "Hide Calendar" : "Show Calendar")
                    }
                    .font(.caption).foregroundStyle(BreakersTheme.cyan)
                }

                if !Calendar.current.isDateInToday(selectedDate) {
                    Button {
                        selectedDate = Calendar.current.startOfDay(for: Date())
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.uturn.left")
                            Text("Jump to Today")
                        }
                        .font(.caption).foregroundStyle(BreakersTheme.darkCyan)
                    }
                }
            }
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        VStack(spacing: 12) {
            Text("Today's Summary")
                .font(.caption.bold())
                .foregroundStyle(BreakersTheme.navy)

            HStack(spacing: 20) {
                SummaryRing(label: "Difficulty", avg: avgRating(\.difficultyRating), color: .red)
                SummaryRing(label: "Teammates", avg: avgRating(\.teammatesRating), color: BreakersTheme.cyan)
                SummaryRing(label: "Coaching", avg: avgRating(\.coachFeedbackRating), color: BreakersTheme.darkCyan)
                SummaryRing(label: "Effort", avg: avgRating(\.effortRating), color: BreakersTheme.navy)
            }

            Text("\(feedbackForDate.count) response\(feedbackForDate.count == 1 ? "" : "s")")
                .font(.caption2).foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(BreakersTheme.cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(BreakersTheme.navy.opacity(0.08), lineWidth: 1))
        .padding(.horizontal)
    }

    // MARK: - Helpers

    private func changeDate(by days: Int) {
        if let newDate = Calendar.current.date(byAdding: .day, value: days, to: selectedDate) {
            selectedDate = Calendar.current.startOfDay(for: newDate)
        }
    }

    private func avgRating(_ kp: KeyPath<PracticeFeedbackEntry, Int>) -> Double {
        guard !feedbackForDate.isEmpty else { return 0 }
        return Double(feedbackForDate.map { $0[keyPath: kp] }.reduce(0, +)) / Double(feedbackForDate.count)
    }
}

// MARK: - Summary Ring

struct SummaryRing: View {
    let label: String; let avg: Double; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().stroke(color.opacity(0.15), lineWidth: 4).frame(width: 44, height: 44)
                Circle().trim(from: 0, to: avg / 5.0).stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 44, height: 44).rotationEffect(.degrees(-90))
                Text(String(format: "%.1f", avg)).font(.system(size: 11, weight: .bold)).foregroundStyle(color)
            }
            Text(label).font(.system(size: 9)).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Feedback Entry Card

struct FeedbackEntryCard: View {
    let entry: PracticeFeedbackEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: entry.isAnonymous ? "eye.slash.fill" : "person.fill")
                    .font(.caption2).foregroundStyle(entry.isAnonymous ? BreakersTheme.cyan : BreakersTheme.navy)
                Text(entry.displayAuthor).font(.caption.bold()).foregroundStyle(BreakersTheme.navy)
                Spacer()
                Text(entry.formattedSubmitTime).font(.system(size: 9)).foregroundStyle(.tertiary)
            }
            HStack(spacing: 8) {
                RatingPill(label: "Diff", value: entry.difficultyRating, color: .red)
                RatingPill(label: "Team", value: entry.teammatesRating, color: BreakersTheme.cyan)
                RatingPill(label: "Coach", value: entry.coachFeedbackRating, color: BreakersTheme.darkCyan)
                RatingPill(label: "Effort", value: entry.effortRating, color: BreakersTheme.navy)
            }
            if !entry.additionalComments.isEmpty {
                Text(entry.additionalComments).font(.caption).foregroundStyle(.secondary)
                    .padding(8).frame(maxWidth: .infinity, alignment: .leading)
                    .background(BreakersTheme.navyLight).clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(12)
        .background(BreakersTheme.cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(BreakersTheme.navy.opacity(0.06), lineWidth: 1))
    }
}

struct RatingPill: View {
    let label: String; let value: Int; let color: Color
    var body: some View {
        HStack(spacing: 3) {
            Text("\(value)").font(.caption2.bold()).foregroundStyle(.white)
                .frame(width: 18, height: 18).background(color).clipShape(Circle())
            Text(label).font(.system(size: 9)).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Thank You Overlay

struct ThankYouOverlay: View {
    @Binding var isShowing: Bool
    var body: some View {
        ZStack {
            Color.black.opacity(0.3).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 50)).foregroundStyle(BreakersTheme.cyan)
                Text("Feedback Submitted!").font(.title2.bold()).foregroundStyle(BreakersTheme.navy)
                Text("RIDGEWOOD YMCA BREAKERS").font(.caption.bold()).tracking(1).foregroundStyle(BreakersTheme.cyan)
            }
            .padding(32)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(radius: 20)
        }
        .onTapGesture { withAnimation { isShowing = false } }
    }
}

// MARK: - Custom Shapes

struct WaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height * 0.5))
        path.addCurve(to: CGPoint(x: rect.width, y: rect.height * 0.5),
                      control1: CGPoint(x: rect.width * 0.35, y: -rect.height * 0.3),
                      control2: CGPoint(x: rect.width * 0.65, y: rect.height * 1.3))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}
