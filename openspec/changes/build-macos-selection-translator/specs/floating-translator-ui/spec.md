## ADDED Requirements

### Requirement: Compact persistent translator window
The application SHALL present a compact, movable and user-resizable translator panel that remains above normal windows and remembers its last position and size.

#### Scenario: Application launches
- **WHEN** the application starts
- **THEN** the translator panel appears with source input, translated output, and compact controls without occupying a large portion of the screen

#### Scenario: User resizes the translator
- **WHEN** the user drags an edge or corner of the translator panel
- **THEN** the panel content adapts to the new size within its supported minimum and maximum bounds and restores that size on the next launch

### Requirement: Settings save lifecycle
The application SHALL close the settings window after a successful plain save and SHALL keep it visible while testing a gateway connection so the test result remains observable.

#### Scenario: Settings are saved without a connection test
- **WHEN** the user clicks Save and all settings pass local validation
- **THEN** the application persists the settings and closes the settings window

### Requirement: Manual translation interaction
The application SHALL allow the user to enter source text manually, start translation, clear content, and copy the result.

#### Scenario: Manual text is submitted
- **WHEN** the user enters valid text and invokes translate
- **THEN** the application shows loading state followed by the result or an actionable error

#### Scenario: Result is copied
- **WHEN** the user invokes copy while a translation result exists
- **THEN** the result is written to the system clipboard and copy feedback is shown

### Requirement: Menu bar controls
The application SHALL expose menu bar controls for showing the panel, translating clipboard content, pausing or resuming selection monitoring, opening settings, and quitting while the main translator window remains open.

#### Scenario: Panel was closed
- **WHEN** the user closes the main translator window using either close control
- **THEN** the entire application process exits and automatic selection monitoring stops

#### Scenario: Settings window is closed
- **WHEN** the user closes only the settings window while the translator window remains open
- **THEN** the translator application continues running

### Requirement: Observable application state
The application SHALL visibly distinguish ready, monitoring, loading, permission-required, configuration-required, and error states.

#### Scenario: First launch lacks configuration and permission
- **WHEN** the application starts without API credentials and Accessibility authorization
- **THEN** it directs the user to settings and System Settings while keeping non-blocked controls usable

### Requirement: Single application instance
The application SHALL keep at most one EurekaTranslator process running for the current user.

#### Scenario: A second launch is attempted
- **WHEN** another EurekaTranslator process starts while one is already running
- **THEN** the new process asks the existing process to show its translator window and then terminates itself
