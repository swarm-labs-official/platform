# Platform Monorepo Changelog

All notable changes to the Swarm Platform monorepo are documented here.
Individual package changelogs live in each package directory.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
Versioning follows [Semantic Versioning](https://semver.org/).

---

## [Unreleased]

## [0.1.0] - 2026-02-22

### Added
- Monorepo scaffold with Melos workspace
- `packages/swarm_theme` v0.1.0 — design tokens and ThemeData
- `packages/swarm_core` v0.1.0 — Result type, AppLogger, LocalStorage, AppException
- `packages/swarm_ui` v0.1.0 — 7 production-ready widgets
- `packages/swarm_network` v0.1.0 — Dio client, interceptors, base repository
- `packages/swarm_analytics` v0.1.0 — Firebase Analytics wrapper, Crashlytics
- `packages/swarm_monetization` v0.1.0 — RevenueCat wrapper, paywall UI
- `apps/demo` v1.0.0 — Swarm Components Explorer reference app
- CI pipeline: format, analyze, test, coverage-gate (80%), dependency-audit, build-android, build-ios
- CD pipeline: two-stage (internal on main merge, beta/prod on tag)
- Branch protection: 2 required approvals, all status checks required
- `CONVENTIONS.md` — org-wide engineering standards
- `docs/RELEASE_STRATEGY.md` — versioning, environments, release process
- `scripts/repo_health_check.sh` — weekly automated health check
