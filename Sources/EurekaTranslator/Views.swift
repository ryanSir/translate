import SwiftUI

private enum AppTheme: String, CaseIterable, Identifiable {
    case warmOrange
    case sunsetAmber
    case skylineBlue
    case mintLeaf
    case violetNight
    case coralWave
    case paperSky
    case seaFoam
    case amberTea
    case graphiteRose

    var id: String { rawValue }

    var label: String {
        switch self {
        case .warmOrange: "暖橙"
        case .sunsetAmber: "暮色琥珀"
        case .skylineBlue: "天际蓝"
        case .mintLeaf: "薄荷绿"
        case .violetNight: "静夜紫"
        case .coralWave: "珊瑚粉"
        case .paperSky: "薄纸天"
        case .seaFoam: "海泡绿"
        case .amberTea: "琥珀茶"
        case .graphiteRose: "深灰玫"
        }
    }

    var accent: Color {
        switch self {
        case .warmOrange: Color(red: 1.00, green: 0.47, blue: 0.23)
        case .sunsetAmber: Color(red: 1.00, green: 0.54, blue: 0.20)
        case .skylineBlue: Color(red: 0.21, green: 0.48, blue: 0.98)
        case .mintLeaf: Color(red: 0.16, green: 0.75, blue: 0.57)
        case .violetNight: Color(red: 0.52, green: 0.42, blue: 0.95)
        case .coralWave: Color(red: 0.97, green: 0.43, blue: 0.61)
        case .paperSky: Color(red: 0.28, green: 0.58, blue: 0.98)
        case .seaFoam: Color(red: 0.07, green: 0.68, blue: 0.62)
        case .amberTea: Color(red: 0.95, green: 0.55, blue: 0.28)
        case .graphiteRose: Color(red: 0.86, green: 0.40, blue: 0.47)
        }
    }

    func surface(for colorScheme: ColorScheme) -> (window: Color, card: Color, border: Color) {
        switch colorScheme {
        case .dark:
            switch self {
            case .warmOrange:
                return (
                    Color(red: 0.055, green: 0.06, blue: 0.075),
                    Color(red: 0.095, green: 0.10, blue: 0.125),
                    Color.white.opacity(0.08)
                )
            case .sunsetAmber:
                return (
                    Color(red: 0.065, green: 0.07, blue: 0.074),
                    Color(red: 0.096, green: 0.094, blue: 0.108),
                    Color(red: 0.97, green: 0.78, blue: 0.55).opacity(0.18)
                )
            case .skylineBlue:
                return (
                    Color(red: 0.050, green: 0.058, blue: 0.087),
                    Color(red: 0.083, green: 0.095, blue: 0.131),
                    Color(red: 0.55, green: 0.70, blue: 0.98).opacity(0.22)
                )
            case .mintLeaf:
                return (
                    Color(red: 0.042, green: 0.07, blue: 0.07),
                    Color(red: 0.079, green: 0.112, blue: 0.104),
                    Color(red: 0.24, green: 0.79, blue: 0.68).opacity(0.20)
                )
            case .violetNight:
                return (
                    Color(red: 0.056, green: 0.056, blue: 0.094),
                    Color(red: 0.096, green: 0.098, blue: 0.148),
                    Color(red: 0.67, green: 0.62, blue: 0.98).opacity(0.24)
                )
            case .coralWave:
                return (
                    Color(red: 0.074, green: 0.058, blue: 0.068),
                    Color(red: 0.112, green: 0.091, blue: 0.110),
                    Color(red: 0.99, green: 0.54, blue: 0.64).opacity(0.20)
                )
            case .paperSky:
                return (
                    Color(red: 0.062, green: 0.066, blue: 0.096),
                    Color(red: 0.096, green: 0.100, blue: 0.150),
                    Color(red: 0.46, green: 0.64, blue: 0.95).opacity(0.20)
                )
            case .seaFoam:
                return (
                    Color(red: 0.054, green: 0.080, blue: 0.087),
                    Color(red: 0.093, green: 0.125, blue: 0.131),
                    Color(red: 0.12, green: 0.74, blue: 0.65).opacity(0.18)
                )
            case .amberTea:
                return (
                    Color(red: 0.078, green: 0.068, blue: 0.048),
                    Color(red: 0.118, green: 0.092, blue: 0.070),
                    Color(red: 0.98, green: 0.71, blue: 0.32).opacity(0.20)
                )
            case .graphiteRose:
                return (
                    Color(red: 0.070, green: 0.070, blue: 0.078),
                    Color(red: 0.107, green: 0.103, blue: 0.112),
                    Color(red: 0.95, green: 0.55, blue: 0.67).opacity(0.18)
                )
            }
        default:
            switch self {
            case .warmOrange:
                return (
                    Color(red: 0.985, green: 0.988, blue: 1.0),
                    Color.white,
                    Color(red: 0.90, green: 0.92, blue: 0.98)
                )
            case .sunsetAmber:
                return (
                    Color(red: 1.00, green: 0.985, blue: 0.953),
                    Color(red: 1.00, green: 0.997, blue: 0.965),
                    Color(red: 1.00, green: 0.905, blue: 0.725)
                )
            case .skylineBlue:
                return (
                    Color(red: 0.96, green: 0.97, blue: 1.0),
                    Color(red: 0.98, green: 0.99, blue: 1.0),
                    Color(red: 0.78, green: 0.86, blue: 1.0)
                )
            case .mintLeaf:
                return (
                    Color(red: 0.96, green: 1.0, blue: 0.98),
                    Color(red: 0.98, green: 1.0, blue: 0.99),
                    Color(red: 0.65, green: 0.95, blue: 0.85)
                )
            case .violetNight:
                return (
                    Color(red: 0.965, green: 0.96, blue: 1.0),
                    Color(red: 0.985, green: 0.98, blue: 1.0),
                    Color(red: 0.84, green: 0.78, blue: 0.98)
                )
            case .coralWave:
                return (
                    Color(red: 1.0, green: 0.964, blue: 0.972),
                    Color(red: 1.0, green: 0.985, blue: 0.988),
                    Color(red: 1.0, green: 0.78, blue: 0.85)
                )
            case .paperSky:
                return (
                    Color(red: 0.98, green: 0.99, blue: 1.0),
                    Color(red: 1.0, green: 1.0, blue: 1.0),
                    Color(red: 0.78, green: 0.86, blue: 1.0)
                )
            case .seaFoam:
                return (
                    Color(red: 0.965, green: 0.995, blue: 0.985),
                    Color(red: 0.985, green: 1.0, blue: 0.98),
                    Color(red: 0.55, green: 0.92, blue: 0.84)
                )
            case .amberTea:
                return (
                    Color(red: 1.0, green: 0.975, blue: 0.93),
                    Color(red: 1.0, green: 0.992, blue: 0.957),
                    Color(red: 1.0, green: 0.80, blue: 0.45)
                )
            case .graphiteRose:
                return (
                    Color(red: 0.99, green: 0.984, blue: 0.99),
                    Color(red: 1.0, green: 0.99, blue: 0.995),
                    Color(red: 0.97, green: 0.70, blue: 0.80)
                )
            }
        }
    }
}

private enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: "跟随系统"
        case .light: "白天"
        case .dark: "黑夜"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

private let presetModels = [
    "gemini-3.6-flash",
    "gpt-5.4",
    "gpt-5.5",
    "gpt-5.6-luna",
    "kimi-k3",
    "kimi-k2.6"
]

struct TranslatorView: View {
    @ObservedObject var model: AppModel
    @Environment(\.openSettings) private var openSettings
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("appearanceMode") private var appearanceMode = AppAppearance.system.rawValue
    @AppStorage("themePreset") private var themePreset = AppTheme.warmOrange.rawValue

    var body: some View {
        VStack(spacing: 12) {
            header
            sourceArea
            resultArea
            footer
        }
        .padding(14)
        .frame(
            minWidth: 360,
            idealWidth: 420,
            maxWidth: .infinity,
            minHeight: 300,
            idealHeight: 350,
            maxHeight: .infinity
        )
        .background(windowBackground)
        .preferredColorScheme(selectedAppearance.colorScheme)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "character.book.closed.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(selectedTheme.accent)
            Text("Eureka 翻译")
                .font(.system(size: 15, weight: .semibold))
            Spacer()
            Circle()
                .fill(statusColor)
                .frame(width: 7, height: 7)
            Text(model.status.label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Button {
                openSettings()
                NSApp.activate(ignoringOtherApps: true)
            } label: {
                Image(systemName: "gearshape")
            }
            .buttonStyle(.plain)
            .help("打开设置")
            Button {
                appearanceMode = effectiveColorScheme == .dark
                    ? AppAppearance.light.rawValue
                    : AppAppearance.dark.rawValue
            } label: {
                Image(systemName: effectiveColorScheme == .dark ? "sun.max" : "moon")
            }
            .buttonStyle(.plain)
            .help(effectiveColorScheme == .dark ? "切换到白天模式" : "切换到黑夜模式")
        }
        .padding(.horizontal, 4)
        .frame(height: 32)
    }

    private var sourceArea: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("原文")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(model.sourceText.count)/4000")
                    .font(.caption2)
                    .foregroundStyle(model.sourceText.count > 4000 ? Color.red : Color.secondary.opacity(0.55))
            }
            TextEditor(text: $model.sourceText)
                .font(.system(size: 14))
                .scrollContentBackground(.hidden)
                .overlay(alignment: .topLeading) {
                    if model.sourceText.isEmpty {
                        Text("选择任意应用中的文字，或在这里输入…")
                            .foregroundStyle(.tertiary)
                            .padding(.top, 1)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(height: 110)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(cardBorder, lineWidth: 1)
        }
    }

    private var resultArea: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("译文")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                if !model.translatedText.isEmpty {
                    Button {
                        model.copyTranslation()
                    } label: {
                        Label(model.copied ? "已复制" : "复制", systemImage: model.copied ? "checkmark" : "doc.on.doc")
                            .font(.caption)
                    }
                    .buttonStyle(.plain)
                }
            }
            Group {
                if case .translating = model.status {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text("正在请求模型… 已等待 \(model.elapsedSeconds) 秒")
                                .foregroundStyle(.secondary)
                        }
                        Button("取消翻译") {
                            model.cancelTranslation()
                        }
                        .font(.caption)
                    }
                } else if case let .error(message) = model.status {
                    Label(message, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .textSelection(.enabled)
                } else if case .configurationRequired = model.status {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("请先配置模型和 API Key").foregroundStyle(.secondary)
                        Button("打开设置") { openSettings() }
                    }
                } else if model.translatedText.isEmpty {
                    Text("译文会显示在这里").foregroundStyle(.tertiary)
                } else {
                    ScrollView {
                        Text(model.translatedText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                }
            }
            .font(.system(size: 14))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxHeight: .infinity)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(cardBorder, lineWidth: 1)
        }
    }

    private var footer: some View {
        HStack(spacing: 10) {
            if !model.accessibilityTrusted {
                Button("开启取词权限") {
                    model.requestAccessibilityPermission()
                }
                .buttonStyle(.borderless)
                .font(.caption)
            } else {
                Button {
                    model.toggleMonitoring()
                } label: {
                    Label(model.monitoringEnabled ? "暂停取词" : "恢复取词",
                          systemImage: model.monitoringEnabled ? "pause.circle" : "play.circle")
                }
                .buttonStyle(.borderless)
                .font(.caption)
            }
            Spacer()
            Button("清空") { model.clear() }
                .keyboardShortcut(.delete, modifiers: [.command])
            Button {
                model.translate()
            } label: {
                Label("翻译", systemImage: "arrow.right.circle.fill")
            }
            .buttonStyle(.borderedProminent)
                .tint(selectedTheme.accent)
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(model.sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 4)
        .frame(height: 38)
    }

    private var statusColor: Color {
        switch model.status {
        case .monitoring: .green
        case .translating: selectedTheme.accent
        case .error, .permissionRequired, .configurationRequired: .orange
        case .ready: .secondary
        }
    }

    private var selectedTheme: AppTheme {
        AppTheme(rawValue: themePreset) ?? .warmOrange
    }

    private var selectedAppearance: AppAppearance {
        AppAppearance(rawValue: appearanceMode) ?? .system
    }

    private var windowBackground: Color {
        selectedTheme.surface(for: effectiveColorScheme).window
    }

    private var cardBackground: Color {
        selectedTheme.surface(for: effectiveColorScheme).card
    }

    private var cardBorder: Color {
        selectedTheme.surface(for: effectiveColorScheme).border
    }

    private var effectiveColorScheme: ColorScheme {
        selectedAppearance.colorScheme ?? colorScheme
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var baseURL: String
    @State private var model: String
    @State private var targetLanguage: String
    @State private var apiKey: String
    @State private var selectedPresetModel: String
    @AppStorage("windowOpacity") private var windowOpacity = 0.95
    @AppStorage("themePreset") private var themePreset = AppTheme.warmOrange.rawValue
    @State private var message = ""
    @State private var testing = false
    @State private var showTestResult = false
    @State private var testSucceeded = false
    @AppStorage("appearanceMode") private var appearanceMode = AppAppearance.system.rawValue

    init() {
        let cfg = AppConfiguration.load()
        let loadedModel = cfg.model
        _baseURL = State(initialValue: cfg.baseURL)
        _model = State(initialValue: loadedModel)
        _targetLanguage = State(initialValue: cfg.targetLanguage)
        _apiKey = State(initialValue: APIKeyStore.readAPIKey())
        _selectedPresetModel = State(initialValue: presetModels.contains(loadedModel) ? loadedModel : "")
    }

    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(spacing: 14) {
                    GroupBox("外观") {
                        VStack(spacing: 12) {
                            HStack {
                                Text("窗口外观")
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Picker("窗口外观", selection: $appearanceMode) {
                                    ForEach(AppAppearance.allCases) { appearance in
                                        Text(appearance.label).tag(appearance.rawValue)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 250)
                            }
                            Divider()
                            HStack {
                                Text("UI 强调色")
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Picker("UI 强调色", selection: $themePreset) {
                                    ForEach(AppTheme.allCases) { theme in
                                        Text(theme.label).tag(theme.rawValue)
                                    }
                                }
                                .pickerStyle(.menu)
                                .frame(width: 250)
                            }
                            Divider()
                            HStack {
                                Text("窗口透明度")
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(Int(windowOpacity * 100))%")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 44, alignment: .trailing)
                                Slider(value: $windowOpacity, in: 0.35 ... 1.0, step: 0.01)
                                    .frame(width: 220)
                                    .onChange(of: windowOpacity) { _, newValue in
                                        PanelController.shared.setWindowOpacity(newValue)
                                    }
                            }
                        }
                        .padding(.vertical, 6)
                    }

                    GroupBox("LLM 网关") {
                        VStack(spacing: 12) {
                            settingsRow("Base URL", text: $baseURL, placeholder: "例如：http://rd-gateway.patsnap.info/v1")
                            settingsRow("模型名称", text: $model, placeholder: "例如：gpt-5.4")
                                .onChange(of: model) { _, value in
                                    syncPresetFromModel(value)
                                }
                            Picker("模型预设", selection: $selectedPresetModel) {
                                Text("自定义输入").tag("")
                                ForEach(presetModels, id: \.self) { preset in
                                    Text(preset).tag(preset)
                                }
                            }
                            .pickerStyle(.menu)
                            .onChange(of: selectedPresetModel) { _, value in
                                if !value.isEmpty { model = value }
                            }
                            settingsRow("API Key", text: $apiKey, placeholder: "输入 API Key", secure: true)
                            Text("API Key 保存在本机应用设置中，不使用钥匙串，也不会请求系统密码。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            settingsRow("目标语言", text: $targetLanguage, placeholder: "例如：简体中文")
                        }
                    }

                    if baseURL.lowercased().hasPrefix("http://") {
                        Label("当前地址使用 HTTP。凭据和文本可能以明文传输，建议生产环境改用 HTTPS。", systemImage: "lock.trianglebadge.exclamationmark")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    HStack {
                        Button("保存") {
                            if save() {
                                dismiss()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)

                        Button {
                            test()
                        } label: {
                            if testing {
                                HStack(spacing: 6) {
                                    ProgressView().controlSize(.small)
                                    Text("测试中…")
                                }
                            } else {
                                Text("保存并测试")
                            }
                        }
                        .disabled(testing)
                        .controlSize(.large)

                        Spacer()
                    }

                    if !message.isEmpty {
                        Label {
                            Text(message)
                                .font(.caption)
                                .textSelection(.enabled)
                                .fixedSize(horizontal: false, vertical: true)
                        } icon: {
                            Image(systemName: statusIcon)
                        }
                        .foregroundStyle(statusColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 10)
        .frame(width: 560, height: 540)
        .preferredColorScheme(selectedAppearance.colorScheme)
        .alert(testSucceeded ? "连接成功" : "连接失败", isPresented: $showTestResult) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(message)
        }
        .onAppear {
            PanelController.shared.setWindowOpacity(windowOpacity)
        }
    }

    @ViewBuilder
    private func settingsRow(
        _ title: String,
        text: Binding<String>,
        placeholder: String,
        secure: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.callout)
                .foregroundStyle(.secondary)
            if secure {
                SecureField(placeholder, text: text)
                    .textFieldStyle(.roundedBorder)
            } else {
                TextField(placeholder, text: text)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private func syncPresetFromModel(_ value: String) {
        selectedPresetModel = presetModels.contains(value) ? value : ""
    }

    @discardableResult
    private func save() -> Bool {
        do {
            let configuration = AppConfiguration(baseURL: baseURL, model: model, targetLanguage: targetLanguage)
            _ = try TranslationClient.endpoint(from: configuration.baseURL)
            configuration.save()
            APIKeyStore.saveAPIKey(apiKey)
            AppModel.shared.refreshIdleStatus()
            message = "已保存"
            testSucceeded = true
            return true
        } catch {
            message = error.localizedDescription
            testSucceeded = false
            return false
        }
    }

    private func test() {
        guard save() else {
            showTestResult = true
            return
        }
        testing = true
        testSucceeded = false
        message = "正在连接 \(baseURL)…"
        let configuration = AppConfiguration(baseURL: baseURL, model: model, targetLanguage: targetLanguage)
        let key = apiKey
        Task {
            do {
                let result = try await TranslationClient().translate(
                    text: "Hello",
                    configuration: configuration,
                    apiKey: key
                )
                message = "连接成功：\(result.prefix(40))"
                testSucceeded = true
            } catch {
                message = error.localizedDescription
                testSucceeded = false
            }
            testing = false
            showTestResult = true
        }
    }

    private var statusIcon: String {
        if testing { return "arrow.triangle.2.circlepath" }
        return testSucceeded ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"
    }

    private var statusColor: Color {
        if testing { return .secondary }
        return testSucceeded ? .green : .red
    }

    private var selectedAppearance: AppAppearance {
        AppAppearance(rawValue: appearanceMode) ?? .system
    }
}
