import AppKit

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow?
    var textView: NSTextView?
    var noteStorage = NoteStorage()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create window
        let rect = NSRect(x: 100, y: 100, width: 600, height: 400)
        window = NSWindow(contentRect: rect, styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        
        window?.title = "TransparentNotePad"
        window?.isOpaque = false
        window?.backgroundColor = NSColor.clear
        window?.level = .floating
        window?.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        
        // Create text view
        let scrollView = NSScrollView(frame: rect)
        textView = NSTextView(frame: scrollView.bounds)
        textView?.font = NSFont.systemFont(ofSize: 14)
        scrollView.documentView = textView
        
        window?.contentView = scrollView
        window?.makeKeyAndOrderFront(nil)
        
        // Global hotkey
        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
            if event.modifierFlags.contains([.command, .shift]) && event.keyCode == 45 {
                self.window?.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
        
        // Auto-save
        Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in
            if let text = self.textView?.string {
                self.noteStorage.save(text)
            }
        }
        
        // Load saved note
        if let saved = noteStorage.load() {
            textView?.string = saved
        }
    }
}

class NoteStorage {
    private let path: URL
    
    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let folder = appSupport.appendingPathComponent("TransparentNotePad")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.path = folder.appendingPathComponent("note.txt")
    }
    
    func save(_ text: String) {
        try? text.write(to: path, atomically: true, encoding: .utf8)
    }
    
    func load() -> String? {
        try? String(contentsOf: path, encoding: .utf8)
    }
}
