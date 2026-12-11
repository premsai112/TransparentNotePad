import SwiftUI
import AppKit

@main
struct TransparentNotePadApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var noteManager = NoteManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(noteManager)
        }
        .windowStyle(.hiddenTitleBar)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        HotkeyManager.shared.registerHotkey()

        if let window = NSApplication.shared.windows.first {
            window.isOpaque = false
            window.backgroundColor = NSColor.clear
            window.level = .floating
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        }
    }
}

struct Note: Identifiable, Codable {
    let id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var tags: [String] = []

    init(title: String = "Untitled", content: String = "") {
        self.id = UUID()
        self.title = title
        self.content = content
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

class NoteManager: NSObject, ObservableObject {
    @Published var notes: [Note] = []
    @Published var selectedNoteID: UUID?
    @Published var searchText = ""
    @Published var isDarkMode = false
    @Published var transparency: Double = 0.95

    private let notesFolder: URL
    private var autoSaveTimer: Timer?

    override init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        self.notesFolder = appSupport.appendingPathComponent("TransparentNotePad")

        super.init()

        try? FileManager.default.createDirectory(at: notesFolder, withIntermediateDirectories: true)
        loadNotes()
        setupAutoSave()
        updateDarkMode()
    }

    private func updateDarkMode() {
        isDarkMode = NSAppearance.currentDrawingAppearance().name == .darkAqua
    }

    var filteredNotes: [Note] {
        if searchText.isEmpty {
            return notes.sorted { $0.updatedAt > $1.updatedAt }
        }
        return notes.filter { note in
            note.title.localizedCaseInsensitiveContains(searchText) ||
            note.content.localizedCaseInsensitiveContains(searchText)
        }.sorted { $0.updatedAt > $1.updatedAt }
    }

    var selectedNote: Binding<Note?> {
        Binding(
            get: { self.notes.first(where: { $0.id == self.selectedNoteID }) },
            set: { newValue in
                if let note = newValue {
                    self.selectedNoteID = note.id
                    self.saveNote(note)
                }
            }
        )
    }

    func createNewNote() {
        let newNote = Note(title: "Note \(notes.count + 1)")
        notes.insert(newNote, at: 0)
        selectedNoteID = newNote.id
        saveNote(newNote)
    }

    func deleteNote(_ note: Note) {
        notes.removeAll { $0.id == note.id }
        try? FileManager.default.removeItem(at: noteFile(for: note.id))

        if selectedNoteID == note.id {
            selectedNoteID = notes.first?.id
        }
    }

    func saveNote(_ note: Note) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            var updatedNote = note
            updatedNote.updatedAt = Date()
            notes[index] = updatedNote

            if let encoded = try? JSONEncoder().encode(updatedNote) {
                try? encoded.write(to: noteFile(for: note.id))
            }
        }
    }

    private func setupAutoSave() {
        autoSaveTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.notes.forEach { self?.saveNote($0) }
        }
    }

    private func loadNotes() {
        do {
            let files = try FileManager.default.contentsOfDirectory(at: notesFolder, includingPropertiesForKeys: nil)
            for file in files where file.pathExtension == "note" {
                if let data = try? Data(contentsOf: file),
                   let note = try? JSONDecoder().decode(Note.self, from: data) {
                    notes.append(note)
                }
            }
            notes.sort { $0.updatedAt > $1.updatedAt }
            selectedNoteID = notes.first?.id
        } catch {
            print("Error loading notes: \(error)")
        }
    }

    private func noteFile(for id: UUID) -> URL {
        notesFolder.appendingPathComponent(id.uuidString).appendingPathExtension("note")
    }

    deinit {
        autoSaveTimer?.invalidate()
    }
}

class HotkeyManager {
    static let shared = HotkeyManager()

    func registerHotkey() {
        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
            if event.modifierFlags.contains([.command, .shift]) && event.keyCode == 45 {
                NSApplication.shared.windows.first?.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var noteManager: NoteManager
    @State private var showSettings = false

    var body: some View {
        ZStack {
            Color.clear
                .background(noteManager.isDarkMode ? Color(nsColor: .controlBackgroundColor).opacity(0.1) : Color.white.opacity(0.05))

            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    SearchBar(text: $noteManager.searchText)

                    Button(action: { noteManager.createNewNote() }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.plain)
                    .help("New note (Cmd+N)")

                    Button(action: { showSettings.toggle() }) {
                        Image(systemName: "gear")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.plain)
                    .help("Settings")
                }
                .padding(12)
                .background(noteManager.isDarkMode ? Color.black.opacity(0.3) : Color.gray.opacity(0.1))

                Divider()

                HStack(spacing: 0) {
                    VStack(spacing: 8) {
                        ForEach(noteManager.filteredNotes) { note in
                            NoteListItem(note: note, isSelected: noteManager.selectedNoteID == note.id)
                                .onTapGesture {
                                    noteManager.selectedNoteID = note.id
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        noteManager.deleteNote(note)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }

                        if noteManager.filteredNotes.isEmpty && noteManager.notes.isEmpty {
                            VStack(spacing: 8) {
                                Text("No notes yet")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Button("Create one") {
                                    noteManager.createNewNote()
                                }
                                .buttonStyle(.bordered)
                            }
                            .frame(maxHeight: .infinity)
                            .frame(maxWidth: .infinity)
                        }

                        Spacer()
                    }
                    .frame(width: 180)
                    .padding(8)
                    .background(noteManager.isDarkMode ? Color.black.opacity(0.2) : Color.gray.opacity(0.05))

                    Divider()

                    if let note = noteManager.selectedNote.wrappedValue {
                        EditorView(note: noteManager.selectedNote)
                            .environmentObject(noteManager)
                    } else {
                        VStack {
                            Text("Select a note or create a new one")
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            if showSettings {
                SettingsPanel(isShowing: $showSettings)
                    .environmentObject(noteManager)
            }
        }
        .background(Color.clear)
        .onAppear {
            if let window = NSApplication.shared.windows.first {
                window.isOpaque = false
                window.backgroundColor = NSColor.clear
                window.level = .floating
                window.setFrame(NSRect(x: 100, y: 100, width: 600, height: 400), display: true)
            }
        }
    }
}

struct NoteListItem: View {
    let note: Note
    let isSelected: Bool
    @EnvironmentObject var noteManager: NoteManager

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title)
                .font(.system(.body, design: .default))
                .lineLimit(1)

            Text(note.content.prefix(50).replacingOccurrences(of: "\n", with: " "))
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(1)

            Text(note.updatedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(isSelected ? Color.blue.opacity(0.3) : Color.clear)
        .cornerRadius(6)
    }
}

struct EditorView: View {
    @Binding var note: Note?
    @EnvironmentObject var noteManager: NoteManager
    @State private var editingTitle = ""
    @State private var editingContent = ""

    var body: some View {
        if var currentNote = note {
            VStack(spacing: 0) {
                TextField("Note title", text: $editingTitle)
                    .font(.system(.title3, design: .default))
                    .padding(12)
                    .background(Color.clear)
                    .onChange(of: editingTitle) { newValue in
                        currentNote.title = newValue
                        noteManager.saveNote(currentNote)
                    }

                Divider()

                TextEditor(text: $editingContent)
                    .font(.system(.body, design: .monospaced))
                    .padding(12)
                    .background(Color.clear)
                    .onChange(of: editingContent) { newValue in
                        currentNote.content = newValue
                        noteManager.saveNote(currentNote)
                    }

                HStack(spacing: 8) {
                    Text("\(editingContent.count) characters • \(editingContent.split(separator: " ").count) words")
                        .font(.caption2)
                        .foregroundColor(.secondary)

                    Spacer()

                    Text("Saved")
                        .font(.caption2)
                        .foregroundColor(.green)
                }
                .padding(8)
                .background(Color(nsColor: .controlBackgroundColor).opacity(0.3))
            }
            .onAppear {
                editingTitle = currentNote.title
                editingContent = currentNote.content
            }
        }
    }
}

struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)

            TextField("Search notes...", text: $text)
                .textFieldStyle(.plain)

            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.3))
        .cornerRadius(6)
    }
}

struct SettingsPanel: View {
    @Binding var isShowing: Bool
    @EnvironmentObject var noteManager: NoteManager

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    isShowing = false
                }

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Settings")
                        .font(.headline)
                    Spacer()
                    Button(action: { isShowing = false }) {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                }

                Divider()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Transparency")
                        .font(.subheadline)

                    HStack(spacing: 12) {
                        Image(systemName: "eye.slash")
                        Slider(value: $noteManager.transparency, in: 0.1...1.0, step: 0.05)
                        Image(systemName: "eye")
                    }
                    .frame(height: 24)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Appearance")
                        .font(.subheadline)

                    HStack {
                        Toggle("Dark Mode", isOn: $noteManager.isDarkMode)
                    }
                }

                Spacer()

                Text("Shortcut: Cmd+Shift+N to show/hide")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(noteManager.isDarkMode ? Color.black : Color.white)
            .cornerRadius(8)
            .frame(width: 300)
            .padding(16)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(NoteManager())
}
