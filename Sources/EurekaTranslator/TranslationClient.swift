import Foundation

enum TranslationError: LocalizedError, Equatable {
    case missingAPIKey
    case missingModel
    case invalidBaseURL
    case inputTooLong
    case emptyResponse
    case http(Int, String)
    case network(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey: "请先在设置中填写 API Key"
        case .missingModel: "请先在设置中填写模型名称"
        case .invalidBaseURL: "Base URL 格式不正确"
        case .inputTooLong: "选中文字超过 4000 字符，请缩短后重试"
        case .emptyResponse: "模型没有返回翻译内容"
        case let .http(code, message): "网关请求失败（HTTP \(code)）：\(message)"
        case let .network(message): "网络请求失败：\(message)"
        }
    }
}

struct ChatRequest: Encodable {
    struct Message: Encodable {
        let role: String
        let content: String
    }
    let model: String
    let messages: [Message]
}

struct ChatResponse: Decodable {
    struct Choice: Decodable {
        struct Message: Decodable { let content: String }
        let message: Message
    }
    let choices: [Choice]
}

struct GatewayErrorResponse: Decodable {
    struct Detail: Decodable { let message: String? }
    let error: Detail?
    let message: String?
}

struct TranslationClient: Sendable {
    var session: URLSession = .shared

    static func systemPrompt(targetLanguage: String) -> String {
        """
        You are a professional literal translation engine for technical and general text. \
        Translate ONLY the exact user-provided text into \(targetLanguage). \
        Do not infer hidden context. Never add, remove, reinterpret, or replace any subject, \
        object, entity, product, agent, tool, action, or condition absent from the source. \
        Preserve ambiguity rather than guessing. In technical or agent-related text, translate \
        call as 调用 unless the source explicitly means a phone call; preserve reflexive emphasis \
        such as yourself as 自己, preserve passive delegation such as delegated as 被委派的, and \
        express ordered before clauses naturally with 先. Return only the translation with no explanation.
        """
    }

    static func endpoint(from baseURL: String) throws -> URL {
        let trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let base = URL(string: trimmed),
              let scheme = base.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              base.host != nil else {
            throw TranslationError.invalidBaseURL
        }
        let path = base.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpointPath = path.isEmpty
            ? trimmed + "/v1/chat/completions"
            : trimmed + "/chat/completions"
        guard let endpoint = URL(string: endpointPath) else {
            throw TranslationError.invalidBaseURL
        }
        return endpoint
    }

    static func parseTranslation(_ data: Data) throws -> String {
        let response = try JSONDecoder().decode(ChatResponse.self, from: data)
        guard let content = response.choices.first?.message.content
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !content.isEmpty else {
            throw TranslationError.emptyResponse
        }
        return content
    }

    func translate(
        text: String,
        configuration: AppConfiguration,
        apiKey: String
    ) async throws -> String {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw TranslationError.missingAPIKey
        }
        guard !configuration.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw TranslationError.missingModel
        }
        let endpoint = try Self.endpoint(from: configuration.baseURL)
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 25
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(ChatRequest(
            model: configuration.model,
            messages: [
                .init(
                    role: "system",
                    content: Self.systemPrompt(targetLanguage: configuration.targetLanguage)
                ),
                .init(role: "user", content: text)
            ]
        ))

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw TranslationError.network("未收到有效的 HTTP 响应")
            }
            guard (200..<300).contains(http.statusCode) else {
                let gateway = try? JSONDecoder().decode(GatewayErrorResponse.self, from: data)
                let raw = gateway?.error?.message ?? gateway?.message ?? String(data: data, encoding: .utf8) ?? "未知错误"
                throw TranslationError.http(http.statusCode, String(raw.prefix(300)))
            }
            return try Self.parseTranslation(data)
        } catch let error as TranslationError {
            throw error
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw TranslationError.network(error.localizedDescription)
        }
    }
}
