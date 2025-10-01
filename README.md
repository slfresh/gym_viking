## GymViking

GymViking is a Flutter-based mobile application scaffolded for a fitness coaching platform that combines Supabase-backed authentication, progress tracking, social engagement, and workout programming. The repository includes multi-platform Flutter targets (Android, iOS, Web, macOS, Windows, Linux) and an opinionated architecture aligned with feature-driven development and Riverpod state management.

The app shell uses an `AuthGate` with a placeholder Home/Profile experience. Feature layer directories are scaffolded and ready for implementation. This README documents the conventions, workflows, and rules to follow when fleshing out the remaining functionality.

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Environment & Secrets](#environment--secrets)
4. [Local Development](#local-development)
5. [Testing Strategy](#testing-strategy)
6. [Widgetbook Workflow](#widgetbook-workflow)
7. [Branching & Git Workflow](#branching--git-workflow)
8. [Continuous Integration](#continuous-integration)
9. [Coding Standards](#coding-standards)
10. [Supabase Integration Guide](#supabase-integration-guide)
11. [Troubleshooting](#troubleshooting)
12. [Community Guidelines](#community-guidelines)
13. [License](#license)

## Project Overview

- **Purpose:** Provide a modular foundation for a fitness coaching app supporting authentication, workout plans, progress tracking, and social features.
- **Platforms:** Flutter targets mobile, desktop, and web from a single codebase.
- **State Management:** Riverpod is the preferred solution for dependency injection and app state orchestration.
- **Backend:** Supabase handles authentication, database, and real-time functionality.
- **Build Tools:** Uses Flutter 3.24+ (SDK constraint `^3.9.2`) with Gradle/Kotlin for Android and Xcode for iOS/macOS builds.
- **Deep Linking:** Supabase magic links return to the app via the custom scheme `io.supabase.gymviking://login-callback/`. Android/iOS manifests are configured for this scheme and must stay in sync with `SUPABASE_REDIRECT_URL`.

## Architecture

GymViking adheres to a feature-first clean architecture. Key rules (summarized from `.cursor-rules/architecture.md`):

- **Feature Modules:** Each feature lives under `lib/src/features/<feature_name>/` with four subdirectories:
  - `presentation/`: UI widgets, screens, and view components. Keep logic minimal.
  - `application/`: State management (Riverpod notifiers, controllers) orchestrating domain use cases.
  - `domain/`: Pure Dart entities, repository interfaces, and business logic.
  - `data/`: Supabase data sources, DTOs, repository implementations.
- **Dependency Flow:** `presentation → application → domain → data`. Higher layers must not reach into lower-level implementation details or cross features.
- **Shared Resources:** Place cross-cutting utilities in `lib/src/core/` (API clients, constants, theme, dependency injection). Reusable UI atoms go in `lib/src/common_widgets/`.
- **Naming:** Use snake_case filenames that mirror class names (`workout_plan_view_model.dart`).
- **Tests Alignment:** Mirror the feature/layer structure under `test/`.

## Environment & Secrets

- **Supabase Credentials:** Create a Supabase project and obtain the project URL and anon/public key.
- **Secret Storage:** Use `.env` with `flutter_dotenv` (or platform keychains) to load secrets at runtime. Never commit secrets.
- **Configuration Flow:** Supabase is initialized inside `bootstrap()` (see `lib/src/core/bootstrap/bootstrap.dart`) after loading environment variables.
- **Magic Link Redirect:** Set `SUPABASE_REDIRECT_URL` in `.env` to match the registered scheme (default `io.supabase.gymviking://login-callback/`). Update Supabase dashboard redirect URLs accordingly.
- **Redirect URIs:** Enable email magic link auth in Supabase and configure redirect URI `io.supabase.flutterquickstart://login-callback/` (update as branding finalizes).

Create a `.env` file by copying the example and filling values:

```
cp .env.example .env
```

`.env.example` (committed) contains the required keys:

```
SUPABASE_URL=your-supabase-url
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_REDIRECT_URL=io.supabase.gymviking://login-callback/
```

Ensure `.env` and other real secret files remain gitignored.

## Local Development

- **Prerequisites:**
  - Flutter SDK per `environment` constraint (`>=3.9.2`), Dart SDK bundled with Flutter.
  - Android Studio or Xcode depending on target platform.
  - Supabase CLI (optional) for local database management.

- **Setup Steps:**
  1. Clone the repository and run `flutter pub get`.
  2. Configure environment variables/secrets (see [Environment & Secrets](#environment--secrets)).
  3. Choose target platform and run:
     - `flutter run` (mobile/web auto-detect)
     - `flutter run -d chrome` (web)
     - `flutter run -d windows` (desktop)
  4. Update `android/app/build.gradle.kts` applicationId and iOS bundle identifiers once branding is finalized.

- **Hot Reload/Restart:** Leverage Flutter hot reload (`r`) for UI changes and hot restart (`R`) when modifying initialization logic.

## Testing Strategy

- **Unit Tests:** Store under `test/features/<feature>/<layer>/`. Aim for 80%+ coverage on domain and application layers.
- **Widget Tests:** Required for every new screen or complex widget. Place under `test/features/<feature>/presentation/`.
- **Golden Tests:** Use for critical visual components; keep goldens alongside widget tests for easy maintenance.
- **Command:** Run `flutter test` locally before committing.

## Widgetbook Workflow

- Widgetbook dependencies (`widgetbook`, `widgetbook_annotation`, `build_runner`) are configured for component-driven development.
- After adding or updating stories:
  1. Run `flutter pub run build_runner build` to generate Widgetbook metadata.
  2. Launch Widgetbook with `flutter run -t widgetbook.dart` to preview components.
- Keep stories co-located with widgets in `presentation/` under a `.stories.dart` naming convention.

## Branching & Git Workflow

- **Branching Strategy:**
  - `main`: production-ready releases.
  - `develop`: integration branch for QA-ready features.
  - Feature branches: `feature/<scope>` (e.g., `feature/auth-magic-link`).
- **Commit Style:** Follow Conventional Commits (`feat:`, `fix:`, `docs:`, etc.) to enable automated changelog generation and semantic versioning.
- **Pull Requests:** Include checklists confirming tests run, Widgetbook stories updated, and documentation added. Provide screenshots/gifs when UI changes occur.

## Continuous Integration

- Set up GitHub Actions under `.github/workflows/` to run `flutter format`, `flutter analyze`, `flutter test`, and any Widgetbook validation.
- Add environment variables/secrets in repository settings for Supabase or API keys as required.
- Consider automations:
  - Dependabot for dependency updates.
  - BugBot or CodeQL for vulnerability detection once the project matures.

## Coding Standards

- **Linting:** Uses `flutter_lints`. Run `flutter analyze` to check compliance.
- **Formatting:** Enforce `dart format .` prior to commits.
- **Null Safety:** Enable and respect null safety (default in Dart 2.12+).
- **Localization & Accessibility:** Plan for localization by keeping strings centralized; run accessibility checks with Flutter’s tools.

## Supabase Integration Guide

- **Schema:** Apply normalized schema and SQL functions from the internal architecture guide (link or docs TBD). Maintain migrations via Supabase SQL editor or CLI.
- **Auth:** Start with email magic link. Plan to extend to passwordless and social providers as required.
- **Data Flow:**
  - `lib/src/core/api/` should expose Supabase client abstractions.
  - Feature repositories under `data/` interact with Supabase via these abstractions.
  - Domain layer defines repository interfaces to decouple application logic from Supabase specifics.
- **Realtime & Storage:** Evaluate using Supabase Realtime for live workout stats and Supabase Storage for media uploads as features evolve.

## Troubleshooting

- **Flutter Doctor:** Run `flutter doctor` to diagnose missing tooling.
- **Platform Issues:**
  - Android: ensure correct Java/JDK 11 setup; update `local.properties` for SDK location.
  - iOS/macOS: run `pod install` in `ios/` or `macos/` when dependencies change.
- **Build Runner:** If build runner watchers hang, clean with `flutter pub run build_runner clean` before rebuilding.

## Community Guidelines

- **Code Reviews:** At least one reviewer approval before merging to `develop`. Encourage pair programming for high-risk features.
- **Issue Tracking:** Document user stories and bugs in GitHub Issues or Jira; link PRs to issues.
- **Documentation:** Update this README, `docs/`, and `.cursor-rules` when architecture or workflows change.
- **Security:** Report vulnerabilities privately to maintainers before public disclosure.

## License

The project currently does not specify a license. Add one under `LICENSE` before public release to clarify usage rights.