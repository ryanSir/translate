## ADDED Requirements

### Requirement: Read selected text with user authorization
The application SHALL request macOS Accessibility authorization and SHALL read selected text only through authorized system APIs.

#### Scenario: Permission is available
- **WHEN** the user selects non-empty text in an application that exposes the Accessibility selected-text attribute
- **THEN** the application captures the selected text without modifying the target application's clipboard

#### Scenario: Target application does not expose selected text
- **WHEN** the user finishes a mouse selection in an application that does not expose the Accessibility selected-text attribute
- **THEN** the application temporarily copies the selection, captures the text, restores every available prior clipboard representation, and translates the captured text

#### Scenario: Permission is unavailable
- **WHEN** Accessibility authorization has not been granted
- **THEN** the application shows an actionable permission state and keeps manual and clipboard translation available

### Requirement: Automatically translate stable selections
The application SHALL debounce selection changes, ignore duplicate or empty selections, and automatically translate the latest stable selection while monitoring is enabled.

#### Scenario: Selection changes rapidly
- **WHEN** multiple distinct selections are observed during the debounce interval
- **THEN** only the latest stable selection is submitted for translation

#### Scenario: Monitoring is paused
- **WHEN** the user pauses automatic selection monitoring
- **THEN** new selections do not trigger translation until monitoring is resumed

### Requirement: Bound captured input
The application MUST reject selected text longer than the supported maximum and SHALL communicate that condition without sending the text to the gateway.

#### Scenario: Oversized selection
- **WHEN** selected text exceeds 4000 characters
- **THEN** no network request is sent and the window displays a length-limit message
