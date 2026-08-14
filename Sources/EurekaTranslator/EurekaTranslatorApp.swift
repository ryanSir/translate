import AppKit
import SwiftUI

final class FloatingPanel: NSPanel {
    private var terminationRequested = false

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func performClose(_ sender: Any?) {
        terminateApplication()
    }

    override func close() {
        if terminationRequested {
            super.close()
        } else {
            terminateApplication()
        }
    }

    func terminateApplication() {
        guard !terminationRequested else { return }
        terminationRequested = true
        NSApp.terminate(nil)
    }
}

@MainActor
final class PanelController {
    static let shared = PanelController()
    private var panel: NSPanel?
    private var persistenceObservers: [NSObjectProtocol] = []
    private var wakeRestoreTask: Task<Void, Never>?
    private let savedFrameKey = "EurekaTranslatorPanel.frame"
    private let savedDisplayIDKey = "EurekaTranslatorPanel.displayID"
    private let savedOpacityKey = "EurekaTranslatorPanel.opacity"

    func show(activate: Bool = true) {
        if panel == nil { createPanel() }
        if let panel {
            applyWindowAppearance(panel)
        }
        panel?.orderFrontRegardless()
        if activate {
            NSApp.activate(ignoringOtherApps: true)
            panel?.makeKey()
        }
    }

    func hide() {
        panel?.orderOut(nil)
    }

    func terminateApplication() {
        if let panel = panel as? FloatingPanel {
            panel.terminateApplication()
        } else {
            NSApp.terminate(nil)
        }
    }

    private func createPanel() {
        let defaultFrame = NSRect(x: 0, y: 0, width: 420, height: 350)
        let panel = FloatingPanel(
            contentRect: defaultFrame,
            styleMask: [
                .titled,
                .fullSizeContentView,
                .closable,
                .miniaturizable,
                .resizable,
                .nonactivatingPanel
            ],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.minSize = NSSize(width: 360, height: 300)
        panel.maxSize = NSSize(width: 620, height: 620)
        panel.contentMinSize = NSSize(width: 360, height: 300)
        panel.contentMaxSize = NSSize(width: 620, height: 620)
        panel.contentView = NSHostingView(rootView: TranslatorView(model: .shared))
        panel.isOpaque = false
        panel.backgroundColor = .clear
        applyWindowAppearance(panel)
        panel.alphaValue = currentWindowOpacity()
        _ = restorePanelState(on: panel)
        trackPanelStateChanges(panel)
        self.panel = panel

        observeWakeNotification()
    }

    private func applyWindowAppearance(_ panel: NSPanel) {
        let value = UserDefaults.standard.string(forKey: "appearanceMode") ?? "system"
        switch value {
        case "light":
            panel.appearance = NSAppearance(named: .aqua)
        case "dark":
            panel.appearance = NSAppearance(named: .darkAqua)
        default:
            panel.appearance = nil
        }
    }

    func setWindowOpacity(_ opacity: Double) {
        guard let panel else { return }
        let clamped = max(0.35, min(1.0, opacity))
        panel.alphaValue = clamped
        UserDefaults.standard.set(clamped, forKey: savedOpacityKey)
    }

    private func currentWindowOpacity() -> CGFloat {
        let raw = UserDefaults.standard.double(forKey: savedOpacityKey)
        if raw > 0 { return max(0.35, min(1.0, raw)) }
        return 0.95
    }

    private func restorePanelState(on panel: NSPanel) -> Bool {
        let defaults = UserDefaults.standard
        guard let frameString = defaults.string(forKey: savedFrameKey),
              let rawDisplayID = defaults.object(forKey: savedDisplayIDKey) as? NSNumber else {
            panel.center()
            return true
        }

        let savedFrame = NSRectFromString(frameString)
        guard savedFrame.width > 0, savedFrame.height > 0 else {
            panel.center()
            return true
        }

        let displayID = rawDisplayID.uint32Value
        let screens = NSScreen.screens
        if screens.isEmpty {
            return false
        }

        if let screen = screens.first(where: { $0.displayID == displayID }) {
            panel.setFrame(clampedFrame(savedFrame, in: screen.visibleFrame), display: false)
            return true
        }

        if let fallback = screenClosest(to: savedFrame, in: screens) {
            panel.setFrame(clampedFrame(savedFrame, in: fallback.visibleFrame), display: false)
            return true
        } else {
            panel.center()
            return true
        }
    }

    private func clampedFrame(_ frame: NSRect, in visibleFrame: NSRect) -> NSRect {
        var width = min(frame.width, visibleFrame.width)
        var height = min(frame.height, visibleFrame.height)
        if width <= 0 || height <= 0 { return visibleFrame }

        var origin = frame.origin
        if origin.x < visibleFrame.minX { origin.x = visibleFrame.minX }
        if origin.y < visibleFrame.minY { origin.y = visibleFrame.minY }
        if origin.x + width > visibleFrame.maxX { origin.x = visibleFrame.maxX - width }
        if origin.y + height > visibleFrame.maxY { origin.y = visibleFrame.maxY - height }

        if width < frame.width { width = max(1, width) }
        if height < frame.height { height = max(1, height) }
        return NSRect(x: origin.x, y: origin.y, width: width, height: height)
    }

    private func screenClosest(to frame: NSRect, in screens: [NSScreen]) -> NSScreen? {
        var bestByArea: (screen: NSScreen, area: CGFloat)?
        for screen in screens {
            let intersection = screen.visibleFrame.intersection(frame)
            let area = intersection.isEmpty ? 0 : (intersection.width * intersection.height)
            if area <= 0 { continue }
            if bestByArea == nil || area > bestByArea!.area {
                bestByArea = (screen, area)
            }
        }
        if let bestByArea {
            return bestByArea.screen
        }

        let center = NSPoint(x: frame.midX, y: frame.midY)
        var bestByDistance: (screen: NSScreen, distance: CGFloat)?
        for screen in screens {
            let distance = distanceSquared(from: center, to: screen.visibleFrame)
            if bestByDistance == nil || distance < bestByDistance!.distance {
                bestByDistance = (screen, distance)
            }
        }
        return bestByDistance?.screen
    }

    private func distanceSquared(from point: NSPoint, to rect: NSRect) -> CGFloat {
        let dx = point.x - rect.midX
        let dy = point.y - rect.midY
        return dx * dx + dy * dy
    }

    private func trackPanelStateChanges(_ panel: NSPanel) {
        let observerCenter = NotificationCenter.default
        let moveObserver = observerCenter.addObserver(
            forName: NSWindow.didMoveNotification,
            object: panel,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.savePanelState()
            }
        }
        let resizeObserver = observerCenter.addObserver(
            forName: NSWindow.didResizeNotification,
            object: panel,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.savePanelState()
            }
        }
        persistenceObservers.append(contentsOf: [moveObserver, resizeObserver])
    }

    private func savePanelState() {
        guard let panel else { return }
        let defaults = UserDefaults.standard
        defaults.set(NSStringFromRect(panel.frame), forKey: savedFrameKey)
        if let displayID = panel.screen?.displayID {
            defaults.set(displayID, forKey: savedDisplayIDKey)
        }
    }

    private func observeWakeNotification() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        let observer = workspaceCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.wakeRestoreTask?.cancel()
                self.wakeRestoreTask = Task {
                    for delayMs in [120, 250, 420, 700, 1100, 1600] {
                        if self.restorePanelState() { return }
                        try? await Task.sleep(for: .milliseconds(delayMs))
                    }
                }
            }
        }
        persistenceObservers.append(observer)
    }

    private func restorePanelState() -> Bool {
        guard let panel else { return true }
        return restorePanelState(on: panel)
    }
}

private extension NSScreen {
    var displayID: UInt32? {
        guard
            let screenNumber = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
        else { return nil }
        return screenNumber.uint32Value
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let showPanelNotification = Notification.Name(
        "com.eureka.translator.showPanel"
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        observeShowPanelRequests()
        if activateExistingInstanceIfNeeded() {
            return
        }
        if redirectMountedDMGCopyToInstalledApplication() {
            return
        }
        if LicenseManager.shared.isAuthorizedNow() {
            launchMainInterface()
        } else {
            LicensePanelController.shared.show {
                self.launchMainInterface()
            }
        }
    }

    private func launchMainInterface() {
        AppModel.shared.start()
        PanelController.shared.show()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        Task { @MainActor in
            if LicenseManager.shared.isAuthorizedNow() {
                PanelController.shared.show()
            } else {
                LicensePanelController.shared.show {
                    PanelController.shared.show()
                }
            }
        }
        return true
    }

    private func observeShowPanelRequests() {
        DistributedNotificationCenter.default().addObserver(
            forName: Self.showPanelNotification,
            object: nil,
            queue: .main
        ) { _ in
            Task { @MainActor in
                PanelController.shared.show()
            }
        }
    }

    private func activateExistingInstanceIfNeeded() -> Bool {
        guard let bundleIdentifier = Bundle.main.bundleIdentifier,
              let existing = NSRunningApplication
                .runningApplications(withBundleIdentifier: bundleIdentifier)
                .first(where: { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier })
        else {
            return false
        }

        DistributedNotificationCenter.default().post(
            name: Self.showPanelNotification,
            object: nil
        )
        existing.activate(options: [])
        NSApp.terminate(nil)
        return true
    }

    private func redirectMountedDMGCopyToInstalledApplication() -> Bool {
        guard Bundle.main.bundlePath.hasPrefix("/Volumes/") else { return false }
        let installedURL = URL(fileURLWithPath: "/Applications/EurekaTranslator.app")
        guard FileManager.default.fileExists(atPath: installedURL.path) else { return false }

        Task { @MainActor in
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            configuration.createsNewApplicationInstance = false
            _ = try? await NSWorkspace.shared.openApplication(
                at: installedURL,
                configuration: configuration
            )
            NSApp.terminate(nil)
        }
        return true
    }
}

@main
struct EurekaTranslatorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = AppModel.shared

    var body: some Scene {
        MenuBarExtra {
            Button("显示翻译窗口") {
                withAuthorization { PanelController.shared.show() }
            }
            Button("翻译剪贴板") {
                withAuthorization { model.translateClipboard() }
            }
            Divider()
            Button(model.monitoringEnabled ? "暂停自动取词" : "恢复自动取词") {
                withAuthorization { model.toggleMonitoring() }
            }
            SettingsLink { Text("设置…") }
            Divider()
            Button("退出 Eureka 翻译") { NSApp.terminate(nil) }
        } label: {
            Image(systemName: "character.book.closed")
        }

        Settings {
            SettingsView()
        }
    }

    private func withAuthorization(_ action: @escaping () -> Void) {
        if LicenseManager.shared.isAuthorizedNow() {
            action()
        } else {
            LicensePanelController.shared.show {
                action()
            }
        }
    }
}
