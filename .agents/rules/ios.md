---
description: iOS — SwiftUI app in apps/ios (later), mockups in mockups/ios, shared contracts with the web API
globs:
  - "apps/ios/**"
  - "mockups/ios/**"
  - "**/*.swift"
paths:
  - "apps/ios/**"
  - "mockups/ios/**"
  - "**/*.swift"
alwaysApply: false
---

# iOS Rules

The native app is the primary field tool (PRODUCT.md "The scene"). It is **not built yet**: it lands in `apps/ios/`
with its own PR. Until then, `mockups/ios/FieldkeyMockups` holds the SwiftUI design mockups; they are design
artifacts, not app code, and nothing in `src/` depends on them.

## When apps/ios lands

- SwiftUI, Swift 6 language mode, strict concurrency complete; warnings as errors.
- Theme from `design-tokens.json` (`/design-implement-ios` generates `Theme.swift`); fonts bundled (Atkinson
  Hyperlegible Next, Literata; SIL OFL). Same precedence and text rule as the web: `.agents/rules/design.md`.
- API client generated from the web host's OpenAPI document (`/openapi/v1.json`); never hand-written DTOs.
- Region bundles are signed SQLite files from R2; verify the Ed25519 signature against the pinned public key before
  opening. Never ship a private key in the app.
- Tests: Swift Testing for logic, XCUITest for journeys; SwiftLint + swift-format in the pre-commit hook and CI
  (macOS runner). Privacy manifest (`PrivacyInfo.xcprivacy`); no third-party analytics or ad SDKs.
- Dependabot gains a `swift` entry; CODEOWNERS gains `apps/ios/`.

## Mockups

- `mockups/ios/` changes go through `/design-mockup-ios` and need the owner's approval before implementation.
- Verify on the simulator against the approved baseline (`/design-verify-ios`).
