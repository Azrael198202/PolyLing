# AGENTS.md

## Project Overview
A Flutter app for simultaneous multilingual translation using card-based UI.
The app automatically detects the input language, translates to a default target language (English), and allows users to add multiple target languages.
- Anonymous users can use the app without login, with a limited number of target languages.
- Logged-in / subscribed users can unlock higher limits and future advanced features.
Translation results are displayed as individual cards, optimized for readability and one-tap copy per language.

## Scope (Phase 2)
### Core Features
* Text input.
* Voice input (recording + placeholder transcription pipeline).
* Document import (PDF/DOCX) with basic text extraction.
* Client-side integration with Google Translation API.
* Automatic source language detection.
* Default translation target: English.
* User can add additional target languages:
- Anonymous users: up to 4 target languages.
- Limits must be configurable via feature flags / entitlement policy.
* Translation results displayed as cards:
- Mobile portrait: vertical list (one card per row).
- Large screen / landscape: adaptive grid (multiple columns).
* Each translation card supports:
- Language label
- Translation text
- One-tap copy action
*Visual style aligned with provided mockups..

### Authentication & Access Model (Phase 1 – No Payment Implementation)
* Login is not required for basic usage.
* Login is required when the user:
- Attempts to exceed the free language limit
- Attempts to access future advanced features
* No actual payment or subscription logic is implemented in Phase 1.
* Subscription and payment checks must be represented by placeholder interfaces and state flags.

## Future/Reserved Interfaces (Do Not Implement Yet)
* Server-side AI translation backend.
* Subscription billing (App Store / Play Store / external).
* Image / handwriting recognition.
* Translation history sync across devices.

## Engineering Constraints
* UI must remain responsive on mobile devices.
* Avoid heavy refactors; architecture must be extension-friendly.
* Do not hardcode limits:
- Use constants / feature flags / entitlement policy.
* Separate concerns clearly (UI / state / services)..

## Deliverables
* Flutter project initialized in this repository.
* Clear project structure under lib/:
- ui/
- services/
- models/
- state/
* Placeholder interfaces for:
- Authentication
- Entitlement / subscription
- Future backend services
* Code should compile and run without any payment integration.

## Working Agreement
* Changes should be incremental.
* Update this document as features evolve.
* Prefer simple, testable abstractions.
* Avoid premature optimization or over-engineering.
