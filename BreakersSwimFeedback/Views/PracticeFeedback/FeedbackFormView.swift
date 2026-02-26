import SwiftUI
import SwiftData

struct FeedbackFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let selectedDate: Date
    var onSubmitted: () -> Void

    @State private var isAnonymous = true
    @State private var authorName = ""
    @State private var difficultyRating = 3
    @State private var teammatesRating = 3
    @State private var coachFeedbackRating = 3
    @State private var effortRating = 3
    @State private var additionalComments = ""
    @State private var showConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 6) {
                        Text("BREAKERS")
                            .font(.title3.bold())
                            .foregroundStyle(BreakersTheme.navy)
                        Text(selectedDate.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                            .font(.caption)
                            .foregroundStyle(BreakersTheme.cyan)
                    }
                    .padding(.top, 8)

                    // Anonymous toggle
                    HStack {
                        Image(systemName: isAnonymous ? "eye.slash.fill" : "eye.fill")
                            .foregroundStyle(isAnonymous ? BreakersTheme.cyan : BreakersTheme.navy)
                        Toggle("Submit Anonymously", isOn: $isAnonymous)
                            .font(.subheadline.bold())
                    }
                    .padding()
                    .background(BreakersTheme.navyLight)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)

                    if !isAnonymous {
                        TextField("Your Name", text: $authorName)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)
                    }

                    // Rating dropdowns
                    VStack(spacing: 16) {
                        ratingDropdown(title: "Practice Difficulty", icon: "flame.fill", color: .red,
                                       rating: $difficultyRating, labelFn: PracticeFeedbackEntry.difficultyLabel)

                        ratingDropdown(title: "Teammates", icon: "person.3.fill", color: BreakersTheme.cyan,
                                       rating: $teammatesRating, labelFn: PracticeFeedbackEntry.teammatesLabel)

                        ratingDropdown(title: "Coach Feedback", icon: "megaphone.fill", color: BreakersTheme.darkCyan,
                                       rating: $coachFeedbackRating, labelFn: PracticeFeedbackEntry.coachLabel)

                        ratingDropdown(title: "Your Effort", icon: "bolt.fill", color: BreakersTheme.navy,
                                       rating: $effortRating, labelFn: PracticeFeedbackEntry.effortLabel)
                    }
                    .padding(.horizontal)

                    // ══════════════════════════════════════
                    // ADDITIONAL COMMENTS BOX
                    // ══════════════════════════════════════
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "text.bubble.fill")
                                .foregroundStyle(BreakersTheme.cyan)
                            Text("Additional Feedback")
                                .font(.subheadline.bold())
                                .foregroundStyle(BreakersTheme.navy)
                        }

                        Text("Anything else about today's practice? What went well, what could improve?")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        ZStack(alignment: .topLeading) {
                            TextEditor(text: $additionalComments)
                                .frame(minHeight: 120)
                                .padding(8)
                                .background(Color(.systemBackground))
                                .scrollContentBackground(.hidden)

                            if additionalComments.isEmpty {
                                Text("Share your thoughts here...")
                                    .font(.subheadline)
                                    .foregroundStyle(.tertiary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 16)
                                    .allowsHitTesting(false)
                            }
                        }
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(BreakersTheme.navy.opacity(0.15), lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        HStack {
                            Spacer()
                            Text("\(additionalComments.count) characters")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .padding(.horizontal)

                    // ══════════════════════════════════════
                    // SUBMIT BUTTON
                    // ══════════════════════════════════════
                    Button {
                        showConfirmation = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "paperplane.fill")
                                .font(.title3)
                            Text("Submit Feedback")
                                .font(.headline.bold())
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [BreakersTheme.navy, BreakersTheme.darkCyan],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: BreakersTheme.navy.opacity(0.35), radius: 8, y: 4)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    Spacer(minLength: 30)
                }
            }
            .navigationTitle("Rate Practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Submit Feedback?", isPresented: $showConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Submit") { submitFeedback() }
            } message: {
                Text(isAnonymous ? "Your feedback will be submitted anonymously." : "Your feedback will be submitted as \(authorName.isEmpty ? "unnamed" : authorName).")
            }
        }
    }

    // MARK: - Rating Dropdown

    private func ratingDropdown(title: String, icon: String, color: Color,
                                rating: Binding<Int>, labelFn: @escaping (Int) -> String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(BreakersTheme.navy)
            }

            Menu {
                ForEach(1...5, id: \.self) { value in
                    Button {
                        rating.wrappedValue = value
                    } label: {
                        HStack {
                            Text("\(value) — \(labelFn(value))")
                            if rating.wrappedValue == value {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Circle()
                        .fill(color)
                        .frame(width: 28, height: 28)
                        .overlay(Text("\(rating.wrappedValue)").font(.caption.bold()).foregroundStyle(.white))

                    Text(labelFn(rating.wrappedValue))
                        .font(.subheadline)
                        .foregroundStyle(BreakersTheme.navy)

                    Spacer()

                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(BreakersTheme.navyLight)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: - Submit

    private func submitFeedback() {
        let entry = PracticeFeedbackEntry(
            date: selectedDate,
            isAnonymous: isAnonymous,
            authorName: authorName,
            difficultyRating: difficultyRating,
            teammatesRating: teammatesRating,
            coachFeedbackRating: coachFeedbackRating,
            effortRating: effortRating,
            additionalComments: additionalComments.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        modelContext.insert(entry)
        dismiss()
        onSubmitted()
    }
}
