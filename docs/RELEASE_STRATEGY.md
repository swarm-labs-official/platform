# Swarm Platform — Release Strategy

> Version: 1.0 | Owner: Platform Architects | Last updated: 2026-02-22

---

## Versioning

### Packages (`packages/*`)

Follow **[Semantic Versioning 2.0](https://semver.org/)**:

```
MAJOR.MINOR.PATCH
```

| Bump | When |
|------|------|
| `MAJOR` | Breaking API change (removing/renaming a public symbol, incompatible behaviour change) |
| `MINOR` | New backwards-compatible feature |
| `PATCH` | Bug fix, docs, dependency bump with no API change |

- `publish_to: none` packages are versioned for internal tooling (Melos diffing, changelogs).
- Breaking changes must be announced in the team channel **before** merging.

### Apps (`apps/*`)

Follow **`MAJOR.MINOR.PATCH+BUILD`**:

```
1.4.2+47
```

- `MAJOR.MINOR.PATCH` — human-readable marketing version (bumped by Product Owner).
- `BUILD` — monotonically increasing integer, auto-incremented by CI on every merge to `main`.

---

## Branching Model

We use **trunk-based development** with short-lived feature branches:

```
main  ←── feat/auth/magic-link   (open ≤ 2 days)
      ←── fix/theme/color-const  (open ≤ 1 day)
      ←── hotfix/1.4.1           (merged same day)
```

- **`main`** is always shippable.
- Feature branches live **≤ 2 working days**; if longer, use feature flags.
- No long-lived `develop` or `release` branches.
- Tags (`v1.4.2`) are the only release artefacts that trigger production CD.

---

## CD Pipeline (Two-Stage)

### Stage 1 — Internal (on every merge to `main`)

| Step | Action |
|------|--------|
| CI | Run full test suite, coverage gate (≥80%), lint |
| Build | Build Android AAB + iOS IPA with `BUILD+1` |
| Deploy | Upload to Firebase App Distribution (internal testers) |
| Notify | Post build link to `#releases-internal` Slack channel |

### Stage 2 — Production (on git tag `v*`)

| Step | Action |
|------|--------|
| Validate | Tag must match `pubspec.yaml` version on `main` |
| Build | Rebuild from the tagged commit |
| Deploy | Submit to Google Play (production track) + App Store (TestFlight → manual promote) |
| Notify | Post release notes to `#releases` + announce in `#general` |

Create a production tag:
```bash
git tag v1.4.2 -m "Release 1.4.2"
git push origin v1.4.2
```

---

## Feature Flags

Use feature flags for:
- Features that span multiple PRs.
- A/B experiments.
- Features that need gradual rollout.
- Anything risky that should be toggleable in production without a deploy.

Integration: Firebase Remote Config (key naming: `flag_<snake_case_feature_name>`).

Flags **must** be cleaned up within **30 days** of full rollout.

---

## Hotfix SLA

| Severity | Definition | SLA |
|----------|-----------|-----|
| P0 — Critical | App crash affecting >10% of users, data loss, security vulnerability | Fix + production deploy within **4 hours** |
| P1 — High | Core flow broken, significant revenue impact | Fix + production deploy within **24 hours** |
| P2 — Medium | Non-critical feature broken, workaround exists | Next scheduled release |

**Hotfix process:**
1. Branch `hotfix/<version>` from the failing production tag.
2. Apply the minimal fix. Do not bundle unrelated changes.
3. Merge directly to `main` after one expedited review.
4. Tag immediately: `v<MAJOR.MINOR.PATCH+1>`.
5. Cherry-pick onto any active feature branches that would conflict.

---

## Package Publish Checklist

Before bumping a package version and merging:

- [ ] `CHANGELOG.md` updated with the new version entry.
- [ ] `pubspec.yaml` version bumped correctly (semver).
- [ ] All dependents in the mono-repo updated if the bump is `MAJOR`.
- [ ] CI green (tests + coverage + lint).
- [ ] PR reviewed by at least one other engineer.
