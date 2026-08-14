import Foundation

struct AppConfiguration: Equatable, Sendable {
    static let defaultBaseURL = "http://rd-gateway.patsnap.info/v1"
    static let defaultModel = "gpt-5.2"

    var baseURL: String
    var model: String
    var targetLanguage: String

    static func load() -> AppConfiguration {
        let defaults = UserDefaults.standard
        let savedModel = defaults.string(forKey: "model")?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return AppConfiguration(
            baseURL: defaults.string(forKey: "baseURL") ?? defaultBaseURL,
            model: savedModel.flatMap { $0.isEmpty ? nil : $0 } ?? defaultModel,
            targetLanguage: defaults.string(forKey: "targetLanguage") ?? "简体中文"
        )
    }

    func save() {
        let defaults = UserDefaults.standard
        defaults.set(baseURL, forKey: "baseURL")
        defaults.set(model, forKey: "model")
        defaults.set(targetLanguage, forKey: "targetLanguage")
    }
}

enum APIKeyStore {
    private static let preferenceKey = "gatewayAPIKey"

    static func readAPIKey() -> String {
        UserDefaults.standard.string(forKey: preferenceKey) ?? ""
    }

    static func saveAPIKey(_ value: String) {
        UserDefaults.standard.set(value, forKey: preferenceKey)
    }
}
