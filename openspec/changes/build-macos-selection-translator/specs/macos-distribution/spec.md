## ADDED Requirements

### Requirement: Reproducible application bundle
The project SHALL provide a script that builds a release executable and assembles a valid macOS `.app` bundle with an Info.plist and application icon resources.

#### Scenario: Release build succeeds
- **WHEN** the build script runs on a supported Apple Silicon Mac with Swift toolchain and Command Line Tools
- **THEN** it produces a launchable `EurekaTranslator.app`

### Requirement: Reproducible DMG artifact
The project SHALL provide a script that places the application bundle and an Applications shortcut into a compressed DMG.

#### Scenario: Packaging succeeds
- **WHEN** the DMG packaging script completes
- **THEN** it produces a mountable DMG containing the application and Applications shortcut

### Requirement: Distribution limitations are documented
The project SHALL document supported macOS versions, configuration, Accessibility authorization, local unsigned execution, and the requirement for signing and notarization before public distribution.

#### Scenario: Developer prepares a public release
- **WHEN** the developer follows the distribution documentation
- **THEN** they can identify the missing certificate-specific signing and notarization steps rather than mistaking the local DMG for a public trusted release

### Requirement: Installed copy owns system permissions
The application SHALL avoid running a mounted-DMG copy when `/Applications/EurekaTranslator.app` is installed, because macOS Accessibility authorization is associated with a specific application copy and signature.

#### Scenario: User launches the DMG copy after installation
- **WHEN** the running bundle is under `/Volumes` and the installed application exists
- **THEN** the mounted copy opens the installed application and terminates itself so only the installed copy requests and uses Accessibility authorization
