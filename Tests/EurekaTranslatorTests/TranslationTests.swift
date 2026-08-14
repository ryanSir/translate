import Foundation
import Testing
@testable import EurekaTranslator

@Test func endpointNormalization() throws {
    let endpoint = try TranslationClient.endpoint(from: "http://example.com/v1/")
    #expect(endpoint.absoluteString == "http://example.com/v1/chat/completions")
}

@Test func localhostEndpointIsSupported() throws {
    let endpoint = try TranslationClient.endpoint(from: "http://localhost:8317/v1")
    #expect(endpoint.absoluteString == "http://localhost:8317/v1/chat/completions")
}

@Test func localhostRootAutomaticallyUsesV1() throws {
    let endpoint = try TranslationClient.endpoint(from: "http://127.0.0.1:8317")
    #expect(endpoint.absoluteString == "http://127.0.0.1:8317/v1/chat/completions")
}

@Test func gatewayDefaultsAreStable() {
    #expect(AppConfiguration.defaultBaseURL == "http://rd-gateway.patsnap.info/v1")
    #expect(AppConfiguration.defaultModel == "gpt-5.2")
}

@Test func invalidEndpointIsRejected() {
    #expect(throws: TranslationError.invalidBaseURL) {
        try TranslationClient.endpoint(from: "not a url")
    }
}

@Test func translationResponseIsParsedAndTrimmed() throws {
    let data = Data(#"{"choices":[{"message":{"content":"  你好  "}}]}"#.utf8)
    #expect(try TranslationClient.parseTranslation(data) == "你好")
}

@Test func emptyTranslationIsRejected() {
    let data = Data(#"{"choices":[{"message":{"content":"   "}}]}"#.utf8)
    #expect(throws: TranslationError.emptyResponse) {
        try TranslationClient.parseTranslation(data)
    }
}

@Test func chatRequestDoesNotForceTemperature() throws {
    let request = ChatRequest(
        model: "gpt-5.5",
        messages: [.init(role: "user", content: "invoke")]
    )
    let object = try #require(
        JSONSerialization.jsonObject(with: JSONEncoder().encode(request)) as? [String: Any]
    )
    #expect(object["temperature"] == nil)
}

@Test func translationPromptRequiresLiteralStatelessOutput() {
    let prompt = TranslationClient.systemPrompt(targetLanguage: "简体中文")
    #expect(prompt.contains("Do not infer hidden context"))
    #expect(prompt.contains("Never add"))
    #expect(prompt.contains("call as 调用"))
    #expect(prompt.contains("delegated as 被委派的"))
}
