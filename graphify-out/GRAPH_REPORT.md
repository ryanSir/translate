# Graph Report - .  (2026-07-27)

## Corpus Check
- Corpus is ~8,621 words - fits in a single context window. You may not need a graph.

## Summary
- 168 nodes · 270 edges · 11 communities (6 shown, 5 thin omitted)
- Extraction: 86% EXTRACTED · 14% INFERRED · 0% AMBIGUOUS · INFERRED: 37 edges (avg confidence: 0.81)
- Token cost: 11,334 input · 5,638 output

## Community Hubs (Navigation)
- [[_COMMUNITY_LLM Translation Client|LLM Translation Client]]
- [[_COMMUNITY_Application State Model|Application State Model]]
- [[_COMMUNITY_macOS App Lifecycle|macOS App Lifecycle]]
- [[_COMMUNITY_OpenSpec Product Design|OpenSpec Product Design]]
- [[_COMMUNITY_Selection Accessibility|Selection Accessibility]]
- [[_COMMUNITY_SwiftUI Interface|SwiftUI Interface]]
- [[_COMMUNITY_OpenSpec Archiving|OpenSpec Archiving]]
- [[_COMMUNITY_OpenSpec Exploration|OpenSpec Exploration]]
- [[_COMMUNITY_Swift Package|Swift Package]]
- [[_COMMUNITY_App Bundle Build|App Bundle Build]]
- [[_COMMUNITY_DMG Packaging|DMG Packaging]]

## God Nodes (most connected - your core abstractions)
1. `AppModel` - 19 edges
2. `AccessibilityMonitor` - 15 edges
3. `TranslationError` - 11 edges
4. `ViewStatus` - 10 edges
5. `Task` - 10 edges
6. `AppDelegate` - 9 edges
7. `String` - 9 edges
8. `TranslationClient` - 9 edges
9. `FloatingPanel` - 7 edges
10. `SettingsView` - 7 edges

## Surprising Connections (you probably didn't know these)
- `OpenSpec Proposal Workflow` --semantically_similar_to--> `macOS Selection Translator Proposal`  [INFERRED] [semantically similar]
  .codex/skills/openspec-propose/SKILL.md → openspec/changes/build-macos-selection-translator/proposal.md
- `OpenSpec Apply Change Workflow` --semantically_similar_to--> `Translator Implementation Plan`  [INFERRED] [semantically similar]
  .codex/skills/openspec-apply-change/SKILL.md → openspec/changes/build-macos-selection-translator/tasks.md
- `chatRequestDoesNotForceTemperature()` --calls--> `ChatRequest`  [INFERRED]
  Tests/EurekaTranslatorTests/TranslationTests.swift → Sources/EurekaTranslator/TranslationClient.swift
- `EurekaTranslator README` --implements--> `macOS Distribution Capability`  [INFERRED]
  README.md → openspec/changes/build-macos-selection-translator/specs/macos-distribution/spec.md
- `Translator Privacy Boundary` --conceptually_related_to--> `UserDefaults Configuration Storage`  [INFERRED]
  README.md → openspec/changes/build-macos-selection-translator/design.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Spec-Driven Translator Change Artifacts** — build_macos_selection_translator_proposal_selection_translator_change, build_macos_selection_translator_design_native_macos_architecture, build_macos_selection_translator_tasks_implementation_plan [EXTRACTED 1.00]
- **EurekaTranslator Capability Suite** — selection_translation_spec_selection_translation, llm_translation_spec_llm_translation, floating_translator_ui_spec_floating_translator_ui, macos_distribution_spec_macos_distribution [EXTRACTED 1.00]
- **Translator Privacy and Safety Model** — readme_privacy_boundary, build_macos_selection_translator_design_userdefaults_configuration, llm_translation_spec_independent_faithful_requests, macos_distribution_spec_installed_copy_permission_ownership [INFERRED 0.85]

## Communities (11 total, 5 thin omitted)

### Community 0 - "LLM Translation Client"
Cohesion: 0.09
Nodes (32): AppConfiguration, Decodable, Encodable, EurekaTranslator, ChatRequest, ChatResponse, Choice, Detail (+24 more)

### Community 1 - "Application State Model"
Cohesion: 0.09
Nodes (17): Equatable, AppModel, ViewStatus, configurationRequired, error, monitoring, permissionRequired, ready (+9 more)

### Community 2 - "macOS App Lifecycle"
Cohesion: 0.11
Nodes (15): App, AppKit, AppDelegate, EurekaTranslatorApp, FloatingPanel, PanelController, Notification, NSApplication (+7 more)

### Community 3 - "OpenSpec Product Design"
Cohesion: 0.10
Nodes (22): Accessibility-First Selection with Clipboard Fallback, Latest-Wins Translation Concurrency, Native macOS Translator Architecture, Swift Package and Shell Distribution, UserDefaults Configuration Storage, Spec-Driven Translator Change, macOS Selection Translator Proposal, Translator Implementation Plan (+14 more)

### Community 4 - "Selection Accessibility"
Cohesion: 0.17
Nodes (11): ApplicationServices, AccessibilityMonitor, ClipboardSnapshot, Item, NSPasteboard, Any, Bool, Data (+3 more)

### Community 5 - "SwiftUI Interface"
Cohesion: 0.24
Nodes (8): AppModel, Color, SettingsView, TranslatorView, Bool, String, SwiftUI, View

## Knowledge Gaps
- **40 isolated node(s):** `PackageDescription`, `ApplicationServices`, `Void`, `Bool`, `Timer` (+35 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `AppModel` connect `Application State Model` to `LLM Translation Client`, `macOS App Lifecycle`, `Selection Accessibility`?**
  _High betweenness centrality (0.252) - this node is a cross-community bridge._
- **Why does `TranslationClient` connect `LLM Translation Client` to `Application State Model`, `SwiftUI Interface`?**
  _High betweenness centrality (0.160) - this node is a cross-community bridge._
- **Why does `AccessibilityMonitor` connect `Selection Accessibility` to `Application State Model`?**
  _High betweenness centrality (0.114) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `AppModel` (e.g. with `AccessibilityMonitor` and `TranslationClient`) actually correct?**
  _`AppModel` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Are the 7 inferred relationships involving `Task` (e.g. with `.copySelectionWithoutChangingClipboard()` and `.start()`) actually correct?**
  _`Task` has 7 INFERRED edges - model-reasoned connections that need verification._
- **What connects `PackageDescription`, `ApplicationServices`, `Void` to the rest of the system?**
  _47 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `LLM Translation Client` be split into smaller, more focused modules?**
  _Cohesion score 0.08906882591093117 - nodes in this community are weakly interconnected._