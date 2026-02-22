# Swarm Platform — Release Strategy

> This document is org-wide law. Every release of every Swarm app and package follows these rules. No exceptions without CTO sign-off.

---

## Versioning

### Platform packages

Semantic versioning: `MAJOR.MINOR.PATCH`

| Bump | When | Required with it |
|------|------|-----------------|
| **PATCH** (0.0.x) | Bug fixes, docs, internal refactors with no API change | CHANGELOG entry |
| **MINOR** (0.x.0) | New features, new APIs, new exports — **fully backward compatible** | CHANGELOG entry |
| **MAJOR** (x.0.0) | **Breaking changes** — removed APIs, renamed params, changed signatures | CHANGELOG entry + migration guide in `docs/migrations/vN.md` |

**Rule:** If App Teams have to change their code when they update, it's a MAJOR bump. When in doubt, bump MAJOR.

### Apps

Format: `MAJOR.MINOR.PATCH+BUILD`

- `MAJOR.MINOR.PATCH` — follows the same semantics as packages, set by engineers
- `BUILD` — **auto-incremented by CI** using `$GITHUB_RUN_NUMBER`. **Never set manually.**
- CI build command: `flutter build --build-number=$GITHUB_RUN_NUMBER`

**Example:** Version 1.3.0, CI run #847 → `1.3.0+847`

---

## Environments

| Environment | Who can access | Trigger | Distribution |
|------------|----------------|---------|-------------|
| **Dev** | Engineers only | Local / feature branch | Run locally |
| **Internal** | Jakob, Nicolas, testers | Every merge to `main` | Firebase App Distribution |
| **Beta** | External beta testers | Git tag `vX.Y.Z-beta.N` | TestFlight + Play Internal Track |
| **Production** | All users | Git tag `vX.Y.Z` | App Store + Play Store (phased) |

### Internal environment

- Triggered automatically on every merge to `main`.
- Build number = GitHub run number.
- Distributed to the `internal-testers` group in Firebase App Distribution.
- Jakob and Nicolas are notified automatically (via Slack/webhook — wire up `SLACK_WEBHOOK_URL` secret).
- No manual steps required. CI handles everything.

### Beta environment

Triggered by pushing a `vX.Y.Z-beta.N` tag:

```bash
git tag v1.3.0-beta.1
git push origin v1.3.0-beta.1
```

- iOS: submitted to TestFlight for internal testing → available immediately to TestFlight internal group.
- Android: uploaded to Play Store internal track.
- No phased rollout. Full distribution to beta group.

### Production environment

Triggered by pushing a `vX.Y.Z` tag:

```bash
git tag v1.3.0
git push origin v1.3.0
```

**Phased rollout — mandatory:**

| Phase | Rollout % | Wait before next phase |
|-------|-----------|----------------------|
| 1 | 10% | 3 days minimum |
| 2 | 50% | 3 days minimum |
| 3 | 100% | — |

If crash rate or ANR rate increases > 0.5% above baseline at any phase → **halt rollout immediately**, investigate, hotfix or roll back.

**App Store:** Submit for review at phase 1 rollout. Use phased release in App Store Connect.
**Play Store:** Use staged rollout in Google Play Console. Halt if issues found.

---

## Branch Strategy: Trunk-Based

```
main ──●──────●────────────────●──────●── ...
       │      │                │      │
       │      └─ feat/button   │      └─ fix/crash-ios-16
       │           (1-2 days)  │             (hours)
       │                       │
       └─ feat/analytics       └─ hotfix/payment-regression
              (1-2 days)             (< 24h)
```

### Rules

- **`main` is always shippable.** Every commit on main could be the next internal build.
- **No long-lived branches.** Feature branches: 1–2 days max. If it takes longer, the scope is too big — split it.
- **No `develop` branch.** We are trunk-based. Features go directly to main via PRs.
- **Short, focused PRs.** One logical change. Max 400 lines. Split larger work into sequential PRs.

### Feature branches

```bash
git checkout -b feat/swarm-network-package
# work, commit per file
git push -u origin feat/swarm-network-package
gh pr create --draft --title "feat(swarm_network): networking package" ...
# iterate, get reviews
# CI green → mark ready → 2 approvals → merge
```

### Hotfix branches

```bash
git checkout -b fix/payment-crash-ios-16
# fix + tests (CI is NOT optional for hotfixes)
git push -u origin fix/payment-crash-ios-16
gh pr create --title "fix(monetization): payment crash on iOS 16" ...
# Fast-track: Architect + CIO review → merge → tag
git tag v1.3.1
git push origin v1.3.1
```

---

## Cutting a Release

### Package release

```bash
# 1. Update version in packages/swarm_ui/pubspec.yaml
#    e.g. version: 0.1.0  →  version: 0.2.0

# 2. Update CHANGELOG.md in the package
#    (See CHANGELOG format below)

# 3. Commit both files
git add packages/swarm_ui/pubspec.yaml packages/swarm_ui/CHANGELOG.md
git -c user.name="Vera" ... commit -m "chore(swarm_ui): release v0.2.0"

# 4. PR → 2 approvals → merge

# 5. Tag (on main after merge)
git tag swarm_ui/v0.2.0
git push origin swarm_ui/v0.2.0
```

### App release

```bash
# 1. Update version in apps/demo/pubspec.yaml
#    version: 1.2.0+0  (build number is auto-set by CI — the +0 is a placeholder)

# 2. Update CHANGELOG.md

# 3. PR → merge → CI builds internal automatically

# 4. Beta (optional)
git tag v1.2.0-beta.1
git push origin v1.2.0-beta.1

# 5. Production
git tag v1.2.0
git push origin v1.2.0
```

---

## Feature Flags

All new user-facing features **must** ship behind Firebase Remote Config flags.

**Default:** `false` (off for all users)
**Rollout path:** internal → 10% → 50% → 100%
**Kill switch:** any feature can be disabled remotely within minutes — no release required

```dart
// Example usage
final isEnabled = await remoteConfig.getBool('feature_advanced_export');
if (isEnabled) {
  // show the feature
}
```

Feature flag keys follow the convention: `feature_<snake_case_feature_name>`

Remove the flag (and branch) once the feature is at 100% for 2+ weeks without issues.

---

## Hotfix Process

Target: **< 24 hours from confirmed issue to users**

1. **Triage** — Confirm the issue via Crashlytics + user reports. Assign severity (P0/P1).
2. **Branch** — `git checkout -b fix/<description>` from `main`.
3. **Fix + tests** — CI is required. No exceptions. A fix without a test is not a fix.
4. **PR** — Fast-track review: Architect + CIO. One peer if available. Aim for < 2h review turnaround.
5. **Merge** — Normal PR process (CI green required).
6. **Tag** — `vX.Y.Z+1` patch version immediately after merge.
7. **Pipeline** — Stage 2 triggers automatically. Submit for expedited App Store review if needed.
8. **Post-mortem** — Within 48h: root cause, timeline, fix, prevention. Document in `docs/decisions/`.

---

## CHANGELOG Format

Every package and app maintains its own `CHANGELOG.md` at the package root.

```markdown
# Changelog

All notable changes to `swarm_ui` are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

## [0.2.0] - 2026-03-01

### Added
- SwarmButton: `ghost` variant for low-emphasis actions (#12)
- SwarmButton: `leadingIcon` and `trailingIcon` slots (#12)

### Changed
- SwarmCard: `padding` parameter is now required (was `md` by default)

### Fixed
- SwarmAvatar: initials were trimmed to 1 char for hyphenated names (#18)

### Breaking
- SwarmTextField: `errorText` renamed to `errorMessage` — update all call sites

## [0.1.0] - 2026-02-22

### Added
- Initial release: SwarmButton, SwarmTextField, SwarmCard, SwarmAvatar,
  SwarmBadge, SwarmEmptyState, SwarmLoadingIndicator
```

**Rules:**
- Every PR that changes user-facing behaviour adds a CHANGELOG entry.
- Breaking changes get their own `### Breaking` section with migration instructions.
- Link to the issue/PR number for traceability.
- `[Unreleased]` section collects changes until a version is cut.

---

## Platform Package Dependency Policy

App Teams pin exact package versions in their apps. When a new package version is released:

1. Platform team announces in #platform channel: what changed, breaking or not.
2. If MINOR/PATCH: App Teams can upgrade at their discretion.
3. If MAJOR: Platform team provides a migration guide. App Teams have **2 sprints** to migrate before the old version is unsupported.

---

*Owner: Cole (DevOps) + Vera (Architect)*
*Approved by: Kael (CTO)*
*Last updated: 2026-02-22*
