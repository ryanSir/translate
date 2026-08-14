import AppKit
import SwiftUI

@MainActor
final class LicenseManager {
    static let shared = LicenseManager()
    private let licensePrefix = "R93"
    private let licenseAuthorizedKey = "EurekaTranslatorLicenseAuthorized"
    private let licenseInstallMarkerKey = "EurekaTranslatorLicenseInstallMarker"
    private let codeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd"
        return formatter
    }()

    func authorizationCode(at date: Date = Date()) -> String {
        "\(licensePrefix)\(codeFormatter.string(from: date))"
    }

    func isAuthorizedNow() -> Bool {
        if hasInstallationChanged() {
            resetAuthorization()
        }
        return UserDefaults.standard.bool(forKey: licenseAuthorizedKey)
    }

    func authorize(_ input: String, at date: Date = Date()) -> Bool {
        let normalized = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let expected = authorizationCode(at: date)
        guard normalized == expected else { return false }
        UserDefaults.standard.set(true, forKey: licenseAuthorizedKey)
        return true
    }

    func resetAuthorization() {
        UserDefaults.standard.removeObject(forKey: licenseAuthorizedKey)
    }

    private func hasInstallationChanged() -> Bool {
        guard let marker = currentInstallMarker() else { return false }
        let savedMarker = UserDefaults.standard.string(forKey: licenseInstallMarkerKey)
        if marker != savedMarker {
            UserDefaults.standard.set(marker, forKey: licenseInstallMarkerKey)
            return true
        }
        return false
    }

    private func currentInstallMarker() -> String? {
        guard
            let executablePath = Bundle.main.executablePath,
            let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String,
            let installDate = executableInstallDate(at: executablePath)
        else {
            return nil
        }
        return "\(executablePath)|\(version)|\(installDate.timeIntervalSince1970)"
    }

    private func executableInstallDate(at path: String) -> Date? {
        guard
            let attr = try? FileManager.default.attributesOfItem(atPath: path),
            let date = attr[.modificationDate] as? Date
        else {
            return nil
        }
        return date
    }
}

struct LicenseActivationView: View {
    @State private var code = ""
    @State private var errorMessage: String?
    let onAuthorized: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("软件授权")
                .font(.headline)
            Text("首次使用请先验证授权码，验证通过后长期有效。")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("授权码获取途径：请联系邮箱 zhangyang@patsnap.com")
                .font(.caption)
                .foregroundStyle(.secondary)

            TextField("请输入授权码", text: $code)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    attempt()
                }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }

            HStack {
                Spacer()
                Button("验证并继续") {
                    attempt()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
        .frame(width: 360)
    }

    private func attempt() {
        if LicenseManager.shared.authorize(code) {
            onAuthorized()
        } else {
            errorMessage = "验证失败，请输入格式为 R93YYYYMMDD 的今日授权码"
        }
    }
}

@MainActor
final class LicensePanelController {
    static let shared = LicensePanelController()
    private var panel: NSPanel?

    func show(onAuthorized: @escaping () -> Void) {
        if let panel {
            panel.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let frame = NSRect(x: 0, y: 0, width: 380, height: 220)
        let panel = NSPanel(
            contentRect: frame,
            styleMask: [.titled, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isOpaque = true
        panel.backgroundColor = NSColor.windowBackgroundColor
        panel.hasShadow = true
        panel.standardWindowButton(.closeButton)?.isHidden = true

        let view = LicenseActivationView {
            onAuthorized()
            self.hide()
        }
        panel.contentView = NSHostingView(rootView: view)
        panel.center()
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.panel = panel
    }

    func hide() {
        panel?.orderOut(nil)
    }
}
