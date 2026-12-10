import SwiftUI

/// The script preloaded on first launch. It teaches the shortcuts while being
/// read, so a new user sees the panel scroll before writing anything.
enum ExampleScript {
    /// Resolved when read, so it follows the language the app is running in.
    static var text: String {
        String(localized: "Example script body")
    }
}

/// Shown once on first launch. The panel sits over the notch and the menu bar
/// icon can hide behind it, so this window says the app is running and where
/// the controls are. The shortcut rows come from `HotKeyCenter.Action`, so the
/// window can never claim a binding the app does not have.
struct WelcomeView: View {
    let onWriteScript: () -> Void

    init(onWriteScript: @escaping () -> Void) {
        self.onWriteScript = onWriteScript
    }

    var body: some View {
        VStack(spacing: 20) {
            heading
            menuBarHint
            shortcuts
            Button("Write your first script", action: onWriteScript)
                .keyboardShortcut(.defaultAction)
        }
        .padding(28)
        .frame(width: 380)
    }

    private var heading: some View {
        Text("Notch Prompter is running")
            .font(.title2.weight(.semibold))
    }

    private var menuBarHint: some View {
        VStack(spacing: 8) {
            Text("Look for this icon in the menu bar.")
            Image("MenuBarIcon")
                .renderingMode(.template)
                .foregroundStyle(.primary)
            Text("The panel may be covering it. The shortcuts work either way.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var shortcuts: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(HotKeyCenter.Action.allCases, id: \.rawValue) { action in
                Text(action.label)
                    .font(.system(.body, design: .monospaced))
            }
        }
    }
}
