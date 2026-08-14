## 1. Project Foundation

- [x] 1.1 Create the Swift Package executable structure, app entry point, metadata, and resource layout
- [x] 1.2 Implement UserDefaults-backed settings and API Key storage without Keychain access

## 2. Translation Core

- [x] 2.1 Implement the OpenAI-compatible Chat Completions request and response client
- [x] 2.2 Implement observable translation state, input validation, cancellation, latest-wins behavior, and clipboard actions
- [x] 2.3 Add unit tests for endpoint normalization, response parsing, validation, and stale-response protection helpers

## 3. Global Selection Monitoring

- [x] 3.1 Implement Accessibility trust detection, permission prompting, and selected-text reading
- [x] 3.2 Implement polling, debounce, duplicate suppression, pause/resume, and maximum-length handling

## 4. Native macOS Interface

- [x] 4.1 Implement the compact always-on-top translator panel and visual states
- [x] 4.2 Implement settings for gateway, model, target language, API Key, and connection testing
- [x] 4.3 Implement menu bar commands, clipboard translation, copy feedback, and lifecycle behavior

## 5. Build and Distribution

- [x] 5.1 Add an application icon, Info.plist generation, and reproducible app-bundle build script
- [x] 5.2 Add DMG packaging with an Applications shortcut and verify the mounted contents
- [x] 5.3 Document setup, permissions, usage, testing, security boundaries, and signing/notarization limitations

## 6. Verification

- [x] 6.1 Run OpenSpec validation, unit tests, and release compilation
- [x] 6.2 Launch-smoke the packaged application, inspect bundle metadata, and record final artifact hashes and sizes
