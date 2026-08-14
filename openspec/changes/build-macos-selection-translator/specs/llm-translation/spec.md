## ADDED Requirements

### Requirement: Configurable OpenAI-compatible gateway
The application SHALL allow users to configure a Base URL, model name, target language, and API Key for an OpenAI-compatible Chat Completions gateway.

#### Scenario: Default configuration is first opened
- **WHEN** the application has no saved Base URL
- **THEN** it pre-fills `http://rd-gateway.patsnap.info/v1` and leaves the API Key and model for the user to complete

### Requirement: Passwordless local API Key storage
The application SHALL store the API Key in its UserDefaults preference domain and MUST NOT access macOS Keychain, request Keychain authorization, or persist the key in source files, logs, or packaged resources.

#### Scenario: Settings are saved
- **WHEN** the user saves a non-empty API Key
- **THEN** the application writes it to its local preference domain and subsequent requests load it without a Keychain password prompt

### Requirement: Translation request contract
The application SHALL send a JSON `POST` request to `<baseURL>/chat/completions` with Bearer authorization, the configured model, and system and user messages, while allowing the selected model to use its supported default temperature.

#### Scenario: Gateway returns a valid response
- **WHEN** the gateway returns a successful response containing `choices[0].message.content`
- **THEN** the application displays the trimmed content as the translation

#### Scenario: Configuration or gateway fails
- **WHEN** configuration is incomplete, transport fails, HTTP status is unsuccessful, or response JSON is invalid
- **THEN** the application displays a safe actionable error without exposing the API Key

### Requirement: Latest request wins
The application SHALL prevent an older translation response from overwriting the result for a newer source text.

#### Scenario: Older request completes last
- **WHEN** a second translation starts before the first translation completes and the first response arrives later
- **THEN** only the second translation result is displayed

### Requirement: Independent faithful translation requests
Each translation request SHALL contain only a strict translation instruction and the current source text, without prior messages or a conversation/session identifier, and SHALL instruct the model not to infer context or add entities absent from the source.

#### Scenario: Ambiguous technical sentence is translated
- **WHEN** the source contains an ambiguous term such as `call` in technical or agent-related text
- **THEN** the result preserves the source ambiguity and explicit entities without inventing products, agents, tools, subjects, or actions
