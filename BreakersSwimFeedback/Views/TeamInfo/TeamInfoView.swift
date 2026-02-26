import SwiftUI
import SwiftData

struct TeamInfoView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Swimmer.name) private var swimmers: [Swimmer]
    @State private var showAddSheet = false

    private var groupedSwimmers: [(String, [Swimmer])] {
        let groups = Dictionary(grouping: swimmers) { $0.ageGroup }
        return AgeGroup.allCases.compactMap { ag in
            guard let list = groups[ag.rawValue], !list.isEmpty else { return nil }
            return (ag.rawValue, list)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if swimmers.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "person.3").font(.system(size: 40)).foregroundStyle(BreakersTheme.cyan.opacity(0.4))
                        Text("No swimmers yet.").font(.subheadline).foregroundStyle(.secondary)
                        Text("Add your team roster to get started.").font(.caption).foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(groupedSwimmers, id: \.0) { group, members in
                            Section(group) {
                                ForEach(members) { swimmer in
                                    HStack(spacing: 12) {
                                        Image(systemName: swimmer.primaryStrokeEnum.icon)
                                            .font(.title3).foregroundStyle(BreakersTheme.cyan)
                                            .frame(width: 32, height: 32)
                                            .background(BreakersTheme.navyLight)
                                            .clipShape(Circle())
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(swimmer.name).font(.subheadline.bold()).foregroundStyle(BreakersTheme.navy)
                                            HStack(spacing: 4) {
                                                Text(swimmer.primaryStroke).font(.caption2).foregroundStyle(BreakersTheme.darkCyan)
                                                if let secondary = swimmer.secondaryStrokeEnum {
                                                    Text("/ \(secondary.rawValue)").font(.caption2).foregroundStyle(.secondary)
                                                }
                                            }
                                        }
                                    }
                                }
                                .onDelete { offsets in for i in offsets { modelContext.delete(members[i]) } }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Team Information")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "person.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) { AddSwimmerSheet() }
        }
    }
}

struct AddSwimmerSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var ageGroup: AgeGroup = .freshman
    @State private var primaryStroke: StrokeGroup = .freestyle
    @State private var secondaryStroke: StrokeGroup?
    @State private var hasSecondary = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Swimmer Info") {
                    TextField("Name", text: $name)
                    Picker("Year", selection: $ageGroup) {
                        ForEach(AgeGroup.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
                Section("Strokes") {
                    Picker("Primary Stroke", selection: $primaryStroke) {
                        ForEach(StrokeGroup.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("Secondary Stroke", isOn: $hasSecondary)
                    if hasSecondary {
                        Picker("Secondary", selection: Binding(
                            get: { secondaryStroke ?? .freestyle },
                            set: { secondaryStroke = $0 }
                        )) {
                            ForEach(StrokeGroup.allCases) { Text($0.rawValue).tag($0) }
                        }
                    }
                }
            }
            .navigationTitle("Add Swimmer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let swimmer = Swimmer(name: name, ageGroup: ageGroup, primaryStroke: primaryStroke,
                                              secondaryStroke: hasSecondary ? secondaryStroke : nil)
                        modelContext.insert(swimmer)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
