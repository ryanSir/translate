import AppKit
import ApplicationServices

@MainActor
final class AccessibilityMonitor {
    var onSelection: ((String) -> Void)?
    var onTrustChanged: ((Bool) -> Void)?

    private var timer: Timer?
    private var globalMouseMonitor: Any?
    private var didDragMouse = false
    private var candidate = ""
    private var candidateSince = Date()
    private var lastDelivered = ""
    private(set) var isRunning = false

    var isTrusted: Bool { AXIsProcessTrusted() }

    func requestPermission() {
        let options = ["AXTrustedCheckOptionPrompt": true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
        onTrustChanged?(isTrusted)
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.45, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.poll() }
        }
        globalMouseMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]
        ) { [weak self] event in
            let eventType = event.type
            let clickCount = event.clickCount
            Task { @MainActor in
                guard let self else { return }
                switch eventType {
                case .leftMouseDown:
                    self.didDragMouse = false
                case .leftMouseDragged:
                    self.didDragMouse = true
                case .leftMouseUp:
                    let shouldCapture = self.didDragMouse || clickCount >= 2
                    self.didDragMouse = false
                    guard shouldCapture else { return }
                    try? await Task.sleep(for: .milliseconds(180))
                    self.captureAfterMouseSelection()
                default:
                    break
                }
            }
        }
        poll()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        if let globalMouseMonitor {
            NSEvent.removeMonitor(globalMouseMonitor)
            self.globalMouseMonitor = nil
        }
        isRunning = false
        candidate = ""
    }

    private func poll() {
        let trusted = isTrusted
        onTrustChanged?(trusted)
        guard trusted, let text = Self.selectedText()?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else { return }

        if text != candidate {
            candidate = text
            candidateSince = Date()
            return
        }
        guard text != lastDelivered, Date().timeIntervalSince(candidateSince) >= 0.5 else { return }
        lastDelivered = text
        onSelection?(text)
    }

    private func captureAfterMouseSelection() {
        guard isTrusted,
              NSWorkspace.shared.frontmostApplication?.bundleIdentifier != Bundle.main.bundleIdentifier
        else { return }

        if let text = Self.selectedText()?.trimmingCharacters(in: .whitespacesAndNewlines),
           !text.isEmpty {
            deliverIfNew(text)
            return
        }
        copySelectionWithoutChangingClipboard()
    }

    private func deliverIfNew(_ text: String) {
        guard text != lastDelivered else { return }
        candidate = text
        lastDelivered = text
        onSelection?(text)
    }

    private func copySelectionWithoutChangingClipboard() {
        let pasteboard = NSPasteboard.general
        let snapshot = ClipboardSnapshot.capture(from: pasteboard)
        let previousChangeCount = pasteboard.changeCount

        guard let keyDown = CGEvent(
            keyboardEventSource: nil,
            virtualKey: 8,
            keyDown: true
        ), let keyUp = CGEvent(
            keyboardEventSource: nil,
            virtualKey: 8,
            keyDown: false
        ) else { return }
        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand
        keyDown.post(tap: .cghidEventTap)
        keyUp.post(tap: .cghidEventTap)

        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(160))
            let copiedText: String?
            if pasteboard.changeCount != previousChangeCount {
                copiedText = pasteboard.string(forType: .string)?
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                copiedText = nil
            }
            snapshot.restore(to: pasteboard)
            if let copiedText, !copiedText.isEmpty {
                self?.deliverIfNew(copiedText)
            }
        }
    }

    private static func selectedText() -> String? {
        let system = AXUIElementCreateSystemWide()
        var focused: CFTypeRef?
        guard AXUIElementCopyAttributeValue(
            system,
            kAXFocusedUIElementAttribute as CFString,
            &focused
        ) == .success, let focused else { return nil }

        var selected: CFTypeRef?
        let element = focused as! AXUIElement
        guard AXUIElementCopyAttributeValue(
            element,
            kAXSelectedTextAttribute as CFString,
            &selected
        ) == .success else { return nil }
        return selected as? String
    }
}

private struct ClipboardSnapshot {
    struct Item {
        let values: [(NSPasteboard.PasteboardType, Data)]
    }

    let items: [Item]

    static func capture(from pasteboard: NSPasteboard) -> ClipboardSnapshot {
        let items = (pasteboard.pasteboardItems ?? []).map { item in
            Item(values: item.types.compactMap { type in
                item.data(forType: type).map { (type, $0) }
            })
        }
        return ClipboardSnapshot(items: items)
    }

    func restore(to pasteboard: NSPasteboard) {
        pasteboard.clearContents()
        guard !items.isEmpty else { return }
        let restoredItems = items.map { item -> NSPasteboardItem in
            let restored = NSPasteboardItem()
            for (type, data) in item.values {
                restored.setData(data, forType: type)
            }
            return restored
        }
        pasteboard.writeObjects(restoredItems)
    }
}
