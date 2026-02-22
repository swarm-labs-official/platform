# Swarm Platform — Engineering Conventions

> **This is law, not a suggestion.** Every engineer working on any Swarm codebase is expected to know and follow this document. When in doubt, ask. When something is missing, open a PR to add it.

---

## Table of Contents

1. [Git Conventions](#git-conventions)
2. [Code Standards](#code-standards)
3. [Package Philosophy](#package-philosophy)
4. [Testing Standards](#testing-standards)
5. [Architecture](#architecture)
6. [PR Process](#pr-process)
7. [Release Process](#release-process)
8. [Documentation](#documentation)
9. [Repo Hygiene](#repo-hygiene)

---

## Git Conventions

### Branch naming — mandatory prefixes

| Prefix | When to use |
|--------|-------------|
| `feat/` | New feature or component |
| `fix/` | Bug fix |
| `chore/` | Build, deps, CI, tooling — no production code change |
| `test/` | Tests only — no production code change |
| `docs/` | Documentation only |
| `refactor/` | Refactor with no functional change |

**Examples:**
```
feat/swarm-button-component
fix/avatar-initials-fallback
chore/update-very-good-analysis
docs/add-contributing-guide
```

No freeform branch names. A branch named `vera-stuff` or `fix2` will be closed.

### Commit messages — Conventional Commits

Format: `type(scope): description`

- **type:** `feat`, `fix`, `chore`, `test`, `docs`, `refactor`, `perf`
- **scope:** package or area (`swarm_ui`, `ci`, `demo`, `swarm_core`)
- **description:** imperative, lowercase, no period

```
feat(swarm_ui): add SwarmButton ghost variant
fix(swarm_theme): correct neutral-50 hex value
test(swarm_core): add edge cases for Result.flatMap
chore(ci): add coverage gate to CI pipeline
docs(README): add melos bootstrap instructions
```

**Breaking changes:** append `!` after scope and include `BREAKING CHANGE:` footer:
```
feat(swarm_ui)!: rename errorText to errorMessage on SwarmTextField

BREAKING CHANGE: update all call sites from errorText: to errorMessage:
```

### Commit frequency — non-negotiable

- **Commit after every completed file.** One file = one commit minimum.
- Finished `swarm_button.dart`? Commit. Finished `swarm_button_test.dart`? Commit.
- If you have been coding for 30 minutes without committing, you are behind.
- Small, atomic commits = easier reviews, easier bisect, clearer history.

### Draft PRs — open immediately

- **All work happens on branches. No exceptions.**
- The moment you push the first commit to a branch — even if it's just a file skeleton — open a Draft PR.
- Do NOT wait until the work is finished.
- The Draft PR body is your task list (checklist format).
- Keep pushing commits as work progresses.
- When CI is green and everything is done, mark it **Ready for Review**.

**Draft PR workflow:**
```bash
git checkout -b feat/swarm-button
# write first file
git add swarm_button.dart && git commit -m "feat(swarm_ui): scaffold SwarmButton"
git push -u origin feat/swarm-button
gh pr create --draft \
  --title "feat(swarm_ui): SwarmButton component" \
  --body "## What
Adds SwarmButton with primary/secondary/destructive/ghost variants.

## Progress
- [ ] Component implementation
- [ ] All variants
- [ ] Loading + disabled states
- [ ] Widget tests
- [ ] Dartdoc

Closes #6"
```

### What never happens

- `git push origin main` (branch protection enforces this after bootstrap)
- Force push to any shared branch
- Commits without a Conventional Commits message
- PRs over 400 lines changed (split the work)
- PRs that don't reference an issue (`Closes #N`)

---

## Code Standards

### Types and safety

- **No `dynamic`.** Every variable, parameter, and return type is explicitly typed.
- **No `!` without a comment** explaining why the null check is safe.
  ```dart
  // Safe: user is guaranteed non-null after AuthGuard.
  final name = user!.name;
  ```
- **No `print()`.** Use `AppLogger` from `swarm_core` everywhere.
- **No hardcoded strings in UI.** Use constants. When l10n is added, use it.
- **No deprecated API usage.** Fix deprecation warnings in the same PR that introduces them.

### File and function size limits

- **No file over 300 lines.** Split into smaller, focused units.
- **No function over 40 lines.** Extract helpers. Name them well.
- **One class per file** (except tightly coupled private helpers).

### Naming conventions

| Thing | Convention | Example |
|-------|-----------|---------|
| Files | `snake_case` | `swarm_button.dart` |
| Classes | `PascalCase` | `SwarmButton` |
| Variables / params | `camelCase` | `isLoading` |
| Constants | `camelCase` | `SwarmSpacing.md` |
| Enums | `PascalCase` / `camelCase` values | `SwarmButtonVariant.primary` |
| Private members | `_camelCase` | `_handleTap()` |

### Import ordering

Sorted, one blank line between groups:
```dart
// 1. Dart SDK
import 'dart:async';
import 'dart:developer';

// 2. Flutter
import 'package:flutter/material.dart';

// 3. External packages (alphabetical)
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 4. Internal packages (alphabetical)
import 'package:swarm_core/swarm_core.dart';
import 'package:swarm_theme/swarm_theme.dart';

// 5. Relative imports (alphabetical)
import '../widgets/swarm_button.dart';
import 'swarm_text_field.dart';
```

### Dartdoc — every public API

Real documentation, not filler. Include: what it does, key parameters, example.

```dart
/// Swarm Platform primary button.
///
/// Supports four [variant]s: primary (filled), secondary (outlined),
/// destructive (red filled), and ghost (text only).
///
/// ```dart
/// SwarmButton(
///   label: 'Sign in',
///   onPressed: _handleSignIn,
///   variant: SwarmButtonVariant.primary,
///   size: SwarmButtonSize.lg,
///   fullWidth: true,
/// )
/// ```
class SwarmButton extends StatelessWidget { ... }
```

---

## Package Philosophy

### Prefer packages over writing code

Before writing any utility, search pub.dev first.

**Decision filter:** >500 likes + actively maintained + null-safe → **use it**.

Only write your own when nothing good exists. Own less code = fewer bugs = less maintenance.

**Things we do NOT write ourselves:**

| Need | Package |
|------|---------|
| Models, equality, copyWith | `freezed` + `json_serializable` |
| Sensitive storage | `flutter_secure_storage` |
| Permissions | `permission_handler` |
| Connectivity | `connectivity_plus` |
| Device info | `device_info_plus` |
| Package info | `package_info_plus` |
| Network client | `dio` via `swarm_network` |
| State management | `flutter_riverpod` |
| Routing | `go_router` |
| Subscriptions | `purchases_flutter` via `swarm_monetization` |

### Package-first rule for new logic

> "If another app could use this, it's a package — not template code."

Before putting anything in `app-template`, ask: "Could another App Team use this?" If yes → `platform/packages/`. If it's truly app-specific → template. The template is the last resort, not the first choice.

### Dependency versions

- Pin exact versions in `pubspec.yaml` for app builds.
- Use `^` ranges for packages to allow patch updates.
- Review dependencies monthly. Outdated majors get issues opened.

---

## Testing Standards

### Coverage requirements

- **80% minimum** — hard CI gate. PRs that drop coverage below 80% cannot merge.
- **90%+ target** — what good looks like.
- **100% on critical paths** — Result<T,E>, auth flows, payment flows.

### What gets tested

- Every public method. Not just happy paths.
- All states: success, error, empty, loading, edge cases (null, zero, max).
- All widget variants: disabled, loading, all sizes, all error states.
- **Descriptive test names.** Not `'test 1'` — `'returns Err when API responds with 401'`.

### Test structure

```dart
group('SwarmButton', () {
  group('primary variant', () {
    testWidgets('renders label text', (tester) async { ... });
    testWidgets('fires onPressed when tapped', (tester) async { ... });
    testWidgets('shows CircularProgressIndicator when loading: true', ...);
    testWidgets('ignores tap when disabled: true', (tester) async { ... });
    testWidgets('expands to full width when fullWidth: true', ...);
  });
});
```

### Mocking

Use `mocktail`. No manual stub classes.

```dart
class MockUserRepository extends Mock implements UserRepository {}

setUp(() {
  mockRepo = MockUserRepository();
  when(() => mockRepo.getUser(any())).thenAnswer((_) async => Ok(testUser));
});
```

---

## Architecture

### Feature-first structure

Every feature is self-contained:
```
features/
└── auth/
    ├── data/
    │   ├── auth_datasource.dart
    │   ├── auth_model.dart
    │   └── auth_repository_impl.dart
    ├── domain/
    │   ├── auth_repository.dart    ← abstract interface
    │   ├── user_entity.dart
    │   └── sign_in_usecase.dart
    └── presentation/
        ├── sign_in_screen.dart
        ├── sign_in_providers.dart
        └── widgets/
            └── sign_in_form.dart
```

**Rules:**
- No cross-feature imports. Features communicate through domain interfaces.
- No business logic in widgets. Widgets call providers; providers call use cases.
- Repository pattern — no direct API calls from providers.
- Use cases are single-responsibility: one public method, one thing.

### State management

- **Riverpod** for all app state. No `StatefulWidget` for business state.
- Providers live in `presentation/` alongside the screen they serve.
- Use `AsyncNotifier` for async state. Use `Notifier` for sync.

### Routing

- **go_router** only. No `Navigator.push` scattered through widgets.
- Typed routes. Guards as `redirect` callbacks.

### UI components

- **swarm_ui** for all shared UI. Do not reinvent components.
- If a component is needed in two features, it goes in `swarm_ui` — open a PR.

---

## PR Process

### Title

Conventional Commits format: `feat(scope): description`

### Body

What changed and **why** (not how — the code shows how).

```markdown
## What
Adds SwarmButton ghost variant for secondary actions where outlined is too heavy.

## Why
Design review flagged that using `secondary` variant for dismiss/cancel actions
gives them too much visual weight compared to the primary CTA.

## Notes for reviewers
The ghost variant shares the same size tokens as secondary. No new tokens needed.

Closes #6
```

### Required reviewers

- **Architect** (Vera) — all packages, structural changes
- **CIO** (Jakob or Nicolas) — any change touching monetization, auth, or CI/CD
- **One peer** — all other PRs

### Hard gates

- ✅ All CI jobs green (format, analyze, test, coverage ≥80%, build-android, build-ios)
- ✅ At least 2 approvals (3 for breaking changes)
- ✅ Branch up to date with main
- ✅ No unresolved comments

### PR size

Max 400 lines changed. If your PR is larger, split it. One logical change per PR.

---

## Release Process

See [`docs/RELEASE_STRATEGY.md`](docs/RELEASE_STRATEGY.md) for the full strategy.

**Quick reference:**
- Packages: semantic versioning (`MAJOR.MINOR.PATCH`)
- Apps: `MAJOR.MINOR.PATCH+$GITHUB_RUN_NUMBER` (build number set by CI)
- Internal: auto-deploy on every merge to main
- Beta: tag `vX.Y.Z-beta.N`
- Production: tag `vX.Y.Z`

### How to cut a package release

```bash
# 1. Update version in pubspec.yaml
# 2. Update CHANGELOG.md
# 3. Commit: "chore(swarm_ui): release v0.2.0"
# 4. PR → review → merge
# 5. Tag: git tag v0.2.0 && git push origin v0.2.0
```

### CHANGELOG format

```markdown
## [0.2.0] - 2026-02-22

### Added
- SwarmButton: `ghost` variant for low-emphasis actions

### Fixed
- SwarmCard: incorrect padding on `sm` variant (was 12px, now 8px)

### Breaking
- SwarmTextField: `errorText` renamed to `errorMessage` — update all call sites
```

---

## Documentation

### Dartdoc is mandatory for all public APIs

If it's public, it has dartdoc. No exceptions. Stale dartdoc is a bug.

### Architecture decisions

Significant decisions go in `docs/decisions/ADR-NNN.md`.

Format:
```markdown
# ADR-001: Use Melos for monorepo management

**Date:** 2026-02-22
**Status:** Accepted
**Authors:** Vera

## Context
[Why this decision was needed]

## Decision
[What was decided]

## Consequences
[What changes as a result]
```

### Update docs with code

Doc changes go in the same PR as the code change. Stale docs are wrong docs. Stale docs get treated as bugs.

---

## Repo Hygiene

**Vera (Platform Architect) owns repo health.**

Weekly checks (automated via `scripts/repo_health_check.sh`):
- No duplicate code
- No deprecated API usage
- No dead code (unused imports, files, params)
- No stale TODOs older than 1 sprint → open an issue or delete
- Dependencies reviewed — outdated majors get upgrade issues opened

**The rule on TODOs in code:**

`TODO` comments in shipped code are only permitted for infrastructure placeholders (e.g. CD secrets). All other TODOs require an open GitHub issue with `TODO(#N):` referencing it. Untracked TODOs are removed at the next health check.

---

*Last updated: 2026-02-22 — Platform Team*
*Owner: Vera (Architect) — PRs to this file require Architect + CIO review.*
