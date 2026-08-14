import AppKit
import Foundation

enum ViewStatus: Equatable {
    case ready
    case monitoring
    case translating
    case permissionRequired
    case configurationRequired
    case error(String)

    var label: String {
        switch self {
        case .ready: "就绪"
        case .monitoring: "正在监听取词"
        case .translating: "正在翻译…"
        case .permissionRequired: "需要辅助功能权限"
        case .configurationRequired: "请先完成网关设置"
        case .error: "翻译失败"
        }
    }
}

@MainActor
final class AppModel: ObservableObject {
    static let shared = AppModel()

    @Published var sourceText = ""
    @Published var translatedText = ""
    @Published var status: ViewStatus = .ready
    @Published var monitoringEnabled = true
    @Published var accessibilityTrusted = false
    @Published var copied = false
    @Published var elapsedSeconds = 0

    let monitor = AccessibilityMonitor()
    private let client = TranslationClient()
    private var translationTask: Task<Void, Never>?
    private var progressTask: Task<Void, Never>?
    private var requestID = 0

    private init() {
        monitor.onSelection = { [weak self] text in self?.receiveSelection(text) }
        monitor.onTrustChanged = { [weak self] trusted in
            guard let self else { return }
            accessibilityTrusted = trusted
            refreshIdleStatus()
        }
    }

    func start() {
        accessibilityTrusted = monitor.isTrusted
        if monitoringEnabled { monitor.start() }
        refreshIdleStatus()
    }

    func requestAccessibilityPermission() {
        monitor.requestPermission()
    }

    func toggleMonitoring() {
        monitoringEnabled.toggle()
        if monitoringEnabled {
            monitor.start()
        } else {
            monitor.stop()
        }
        refreshIdleStatus()
    }

    func receiveSelection(_ text: String) {
        guard monitoringEnabled else { return }
        guard text.count <= 4000 else {
            status = .error(TranslationError.inputTooLong.localizedDescription)
            PanelController.shared.show()
            return
        }
        sourceText = text
        PanelController.shared.show(activate: false)
        translate()
    }

    func translateClipboard() {
        guard let text = NSPasteboard.general.string(forType: .string), !text.isEmpty else {
            status = .error("剪贴板中没有可翻译的文本")
            PanelController.shared.show()
            return
        }
        sourceText = text
        PanelController.shared.show()
        translate()
    }

    func translate() {
        let text = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        guard text.count <= 4000 else {
            status = .error(TranslationError.inputTooLong.localizedDescription)
            return
        }

        let configuration = AppConfiguration.load()
        let apiKey = APIKeyStore.readAPIKey()
        guard !configuration.model.isEmpty, !apiKey.isEmpty else {
            status = .configurationRequired
            return
        }

        translationTask?.cancel()
        progressTask?.cancel()
        requestID += 1
        let activeID = requestID
        translatedText = ""
        elapsedSeconds = 0
        status = .translating
        progressTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self?.elapsedSeconds += 1
            }
        }
        translationTask = Task { [weak self] in
            guard let self else { return }
            do {
                let result = try await client.translate(
                    text: text,
                    configuration: configuration,
                    apiKey: apiKey
                )
                guard !Task.isCancelled, activeID == requestID else { return }
                progressTask?.cancel()
                translatedText = result
                status = .ready
                refreshIdleStatus()
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled, activeID == requestID else { return }
                progressTask?.cancel()
                status = .error(error.localizedDescription)
            }
        }
    }

    func cancelTranslation() {
        translationTask?.cancel()
        progressTask?.cancel()
        requestID += 1
        status = .ready
        refreshIdleStatus()
    }

    func clear() {
        translationTask?.cancel()
        progressTask?.cancel()
        requestID += 1
        sourceText = ""
        translatedText = ""
        refreshIdleStatus()
    }

    func copyTranslation() {
        guard !translatedText.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(translatedText, forType: .string)
        copied = true
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            copied = false
        }
    }

    func refreshIdleStatus() {
        if case .translating = status { return }
        if AppConfiguration.load().model.isEmpty || APIKeyStore.readAPIKey().isEmpty {
            status = .configurationRequired
        } else if monitoringEnabled && !accessibilityTrusted {
            status = .permissionRequired
        } else {
            status = monitoringEnabled ? .monitoring : .ready
        }
    }
}
