import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct TeamExpectationsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TeamDocument.dateAdded, order: .reverse) private var documents: [TeamDocument]
    @State private var selectedCategory = "All"
    @State private var showAddSheet = false

    private var filteredDocs: [TeamDocument] {
        if selectedCategory == "All" { return documents }
        return documents.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "All", isSelected: selectedCategory == "All") { selectedCategory = "All" }
                        ForEach(TeamDocument.categories, id: \.self) { cat in
                            FilterChip(label: cat, isSelected: selectedCategory == cat) { selectedCategory = cat }
                        }
                    }
                    .padding(.horizontal).padding(.vertical, 10)
                }
                .background(BreakersTheme.navyLight)

                if filteredDocs.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text").font(.system(size: 40)).foregroundStyle(BreakersTheme.cyan.opacity(0.4))
                        Text("No documents yet.").font(.subheadline).foregroundStyle(.secondary)
                        Text("Add team rules, expectations, or practice standards.")
                            .font(.caption).foregroundStyle(.tertiary).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredDocs) { doc in
                            NavigationLink {
                                DocDetailView(document: doc)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: doc.iconName)
                                        .font(.title3).foregroundStyle(BreakersTheme.cyan)
                                        .frame(width: 36, height: 36)
                                        .background(BreakersTheme.navyLight)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(doc.title).font(.subheadline.bold()).foregroundStyle(BreakersTheme.navy)
                                        HStack(spacing: 6) {
                                            Text(doc.category).font(.caption2).padding(.horizontal, 6).padding(.vertical, 2)
                                                .background(BreakersTheme.cyanLight).clipShape(Capsule())
                                                .foregroundStyle(BreakersTheme.darkCyan)
                                            Text(doc.formattedDate).font(.caption2).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                        .onDelete { offsets in for i in offsets { modelContext.delete(filteredDocs[i]) } }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Team Expectations")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) { AddDocSheet() }
        }
    }
}

struct FilterChip: View {
    let label: String; let isSelected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(label).font(.caption.bold())
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(isSelected ? BreakersTheme.navy : BreakersTheme.navyLight)
                .foregroundStyle(isSelected ? .white : BreakersTheme.navy)
                .clipShape(Capsule())
        }
    }
}

struct AddDocSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var category = "General"
    @State private var notes = ""
    @State private var showingFilePicker = false
    @State private var importedData: Data?
    @State private var importedFileName = ""
    @State private var importedFileType = "text"

    var body: some View {
        NavigationStack {
            Form {
                Section("Document Info") {
                    TextField("Title", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(TeamDocument.categories, id: \.self) { Text($0) }
                    }
                }
                Section("Content") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)

                    Button { showingFilePicker = true } label: {
                        Label(importedData != nil ? importedFileName : "Import File", systemImage: "doc.badge.plus")
                    }
                }
            }
            .navigationTitle("Add Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let doc = TeamDocument(title: title, category: category, fileName: importedFileName,
                                               fileType: importedFileType, fileData: importedData, notes: notes)
                        modelContext.insert(doc)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .fileImporter(isPresented: $showingFilePicker, allowedContentTypes: [.pdf, .plainText, .image]) { result in
                if case .success(let url) = result {
                    importedFileName = url.lastPathComponent
                    if url.startAccessingSecurityScopedResource() {
                        importedData = try? Data(contentsOf: url)
                        url.stopAccessingSecurityScopedResource()
                    }
                    if url.pathExtension == "pdf" { importedFileType = "pdf" }
                    else if ["png","jpg","jpeg"].contains(url.pathExtension.lowercased()) { importedFileType = "image" }
                    else { importedFileType = "text" }
                }
            }
        }
    }
}

struct DocDetailView: View {
    let document: TeamDocument
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: document.iconName).font(.title).foregroundStyle(BreakersTheme.cyan)
                    VStack(alignment: .leading) {
                        Text(document.title).font(.title2.bold()).foregroundStyle(BreakersTheme.navy)
                        Text(document.category).font(.caption).foregroundStyle(BreakersTheme.darkCyan)
                    }
                }
                Divider()
                if !document.notes.isEmpty {
                    Text(document.notes).font(.body)
                }
                if document.fileData != nil {
                    Label("File attached: \(document.fileName)", systemImage: "paperclip")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
