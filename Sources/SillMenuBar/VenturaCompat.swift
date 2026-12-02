import AppKit
import SwiftUI

// macOS 13 (Ventura) stand-ins for the few SwiftUI and AppKit calls Sill.app uses that are macOS 14's.
// Each takes macOS 14's own API when it is there, so macOS 14 and later behave exactly as before.

extension View {
    /// `onChange(of:) { _, new in … }` (macOS 14) or the one-value `onChange(of:perform:)` before it.
    @ViewBuilder
    func onChangeCompat<V: Equatable>(of value: V, perform action: @escaping (V) -> Void) -> some View {
        if #available(macOS 14, *) {
            onChange(of: value) { _, new in action(new) }
        } else {
            onChange(of: value, perform: action)
        }
    }
}

enum VoiceOver {
    /// Has VoiceOver say `text`: SwiftUI's AccessibilityNotification (macOS 14), else AppKit's
    /// announcement request on the app.
    @MainActor
    static func announce(_ text: String) {
        if #available(macOS 14, *) {
            AccessibilityNotification.Announcement(text).post()
        } else {
            NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested,
                                 userInfo: [.announcement: text, .priority: NSAccessibilityPriorityLevel.high.rawValue])
        }
    }
}

extension NSApplication {
    /// `activate()` (macOS 14, cooperative) or `activate(ignoringOtherApps:)` before it.
    func activateCompat() {
        if #available(macOS 14, *) {
            activate()
        } else {
            activate(ignoringOtherApps: true)
        }
    }
}
