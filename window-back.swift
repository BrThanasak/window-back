// After Cmd+Tab to an app with no window on screen, asks it to show one, like a click on its Dock icon.
// Needs no permission. Logs only the apps it reopened. Self-check: ./window-back test
import AppKit

// To leave more apps alone, add their bundle ids here, then run ./install.sh
let excluded: Set = ["com.apple.finder", "com.apple.universalcontrol"]

// Cmd+Tab switches when Command is released. A Dock click has a newer mouse event, and
// Spotlight or a shortcut tool switches with Command long released or still held.
// shortcut: any modifier key released just before a switch looks like Cmd+Tab; watch the Tab key (needs a permission) if that annoys
func looksLikeCmdTab(sinceModifier: Double, sinceClick: Double, commandHeld: Bool) -> Bool {
    !commandHeld && sinceModifier < 1 && sinceModifier < sinceClick
}

func isRealWindow(_ w: [String: Any], of pid: pid_t) -> Bool {
    guard w[kCGWindowOwnerPID as String] as? pid_t == pid, w[kCGWindowLayer as String] as? Int == 0,
          w[kCGWindowAlpha as String] as? Double ?? 1 > 0,
          let b = w[kCGWindowBounds as String] as? [String: Double] else { return false }
    return b["Width"] ?? 0 >= 50 && b["Height"] ?? 0 >= 50 // some apps keep tiny invisible helper windows
}

func hasWindowOnScreen(_ pid: pid_t) -> Bool {
    let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
    guard let list = list as? [[String: Any]] else { return true } // unknown: do nothing
    return list.contains { isRealWindow($0, of: pid) }
}

if CommandLine.arguments.contains("test") {
    precondition(looksLikeCmdTab(sinceModifier: 0.05, sinceClick: 9, commandHeld: false))
    precondition(!looksLikeCmdTab(sinceModifier: 0.5, sinceClick: 0.1, commandHeld: false), "Dock click")
    precondition(!looksLikeCmdTab(sinceModifier: 5, sinceClick: 9, commandHeld: false), "opened by itself")
    precondition(!looksLikeCmdTab(sinceModifier: 0.1, sinceClick: 9, commandHeld: true), "shortcut tool")
    func window(_ pid: pid_t, layer: Int = 0, alpha: Double = 1, width: Double = 800) -> [String: Any] {
        [kCGWindowOwnerPID as String: pid, kCGWindowLayer as String: layer, kCGWindowAlpha as String: alpha,
         kCGWindowBounds as String: ["Width": width, "Height": 600.0]]
    }
    precondition(isRealWindow(window(7), of: 7))
    precondition(![window(8), window(7, layer: 25), window(7, alpha: 0), window(7, width: 1)].contains { isRealWindow($0, of: 7) })
    print("ok")
    exit(0)
}

setvbuf(stdout, nil, _IOLBF, 0)
let workspace = NSWorkspace.shared
var current = workspace.frontmostApplication

let observer = workspace.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { note in
    guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
    let previous = current
    current = app
    func since(_ type: CGEventType) -> Double { CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: type) }
    guard looksLikeCmdTab(sinceModifier: since(.flagsChanged), sinceClick: min(since(.leftMouseDown), since(.leftMouseUp)),
                          commandHeld: CGEventSource.flagsState(.combinedSessionState).contains(.maskCommand)),
          app.activationPolicy == .regular, app.isFinishedLaunching,
          !excluded.contains(app.bundleIdentifier ?? ""), let url = app.bundleURL else { return }
    // Give a hidden app or another Space a moment to show its windows first.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
        // After Cmd+Q or Cmd+H macOS picks the next app, not the user.
        guard current == app, !app.isTerminated, previous?.isTerminated != true, previous?.isHidden != true,
              !hasWindowOnScreen(app.processIdentifier) else { return }
        workspace.openApplication(at: url, configuration: .init()) { _, error in
            print("\(Date()) \(app.localizedName ?? "?") \(error.map { "FAILED: \($0.localizedDescription)" } ?? "reopened")")
        }
    }
}
print("\(Date()) ready")
CFRunLoopRun()
