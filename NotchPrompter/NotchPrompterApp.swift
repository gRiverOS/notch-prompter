import SwiftUI

@main
struct NotchPrompterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("Notch Prompter", image: "MenuBarIcon") {
            Button("Edit Script…") { delegate.openEditor() }
            Button(delegate.isPanelVisible ? "Hide Panel" : "Show Panel") {
                delegate.togglePanel()
            }
            Menu("Shortcuts") {
                ForEach(HotKeyCenter.Action.allCases, id: \.rawValue) { action in
                    if delegate.failedHotKeys.contains(action) {
                        Text("\(action.label)  (unavailable)")
                    } else {
                        Text(action.label)
                    }
                }
            }
            Button("Show Welcome") { delegate.openWelcome() }
            Divider()
            Button("Quit") { NSApplication.shared.terminate(nil) }
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject, NSWindowDelegate {
    private let store: SettingsStore
    let engine: PrompterEngine
    private var panel: PrompterPanel?
    private var editorWindow: NSWindow?
    private var welcomeWindow: NSWindow?
    private let draft = ScriptDraft(text: "")
    private let hotKeys = HotKeyCenter()
    @Published private(set) var isPanelVisible = false
    @Published private(set) var failedHotKeys: [HotKeyCenter.Action] = []

    override init() {
        let store = UserDefaultsStore()
        self.store = store
        self.engine = PrompterEngine(clock: DisplayLinkClock(), store: store)
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        hotKeys.handler = { [weak self] action in
            Task { @MainActor in self?.handle(action) }
        }
        hotKeys.register()
        failedHotKeys = hotKeys.failed
        showPanel()
        applyFirstRun()
    }

    /// Loads the example and marks the welcome as seen before opening the window,
    /// so the panel already has text behind it.
    private func applyFirstRun() {
        // The XCTest host launches this real app against the user's real
        // UserDefaults. Without this guard, a test run on a machine whose stored
        // script is empty would write the example over it.
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else { return }
        let outcome = FirstRun.decide(hasSeenWelcome: store.hasSeenWelcome, storedScript: engine.text)
        if outcome.loadsExampleScript { engine.text = ExampleScript.text }
        if outcome.marksWelcomeSeen { store.hasSeenWelcome = true }
        if outcome.showsWelcome { openWelcome() }
    }

    /// Reuses the window while it is open, like `openEditor()`. The window sizes
    /// itself from the view, so a longer language or a sixth shortcut cannot clip it.
    func openWelcome() {
        if welcomeWindow == nil {
            let window = NSWindow(contentViewController: NSHostingController(
                rootView: WelcomeView { [weak self] in
                    self?.welcomeWindow?.close()
                    self?.openEditor()
                }
            ))
            window.title = String(localized: "Welcome")
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            welcomeWindow = window
        }
        welcomeWindow?.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func togglePanel() {
        isPanelVisible ? hidePanel() : showPanel()
    }

    func openEditor() {
        draft.text = engine.text
        if editorWindow == nil {
            let window = NSWindow(
                contentRect: CGRect(x: 0, y: 0, width: 480, height: 360),
                styleMask: [.titled, .closable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = String(localized: "Script")
            window.contentView = NSHostingView(rootView: ScriptEditorView(draft: draft))
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            editorWindow = window
        }
        editorWindow?.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        let closing = notification.object as? NSWindow
        if closing === welcomeWindow {
            welcomeWindow = nil
            return
        }
        guard closing === editorWindow else { return }
        if draft.text != engine.text {
            engine.text = draft.text
        }
    }

    private func handle(_ action: HotKeyCenter.Action) {
        switch action {
        case .togglePlay: engine.togglePlay()
        case .speedUp: engine.increaseSpeed()
        case .speedDown: engine.decreaseSpeed()
        case .reset: engine.reset()
        case .toggleVisibility: togglePanel()
        }
    }

    private func showPanel() {
        if panel == nil { panel = PrompterPanel(engine: engine) }
        panel?.reposition()
        panel?.orderFrontRegardless()
        isPanelVisible = true
    }

    private func hidePanel() {
        panel?.orderOut(nil)
        engine.pause()
        isPanelVisible = false
    }
}
