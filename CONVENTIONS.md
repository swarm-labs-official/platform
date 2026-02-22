# Swarm Platform — Conventions

A concise, non-negotiable set of rules for every engineer on the platform mono-repo.

---

## Branch Naming

| Type | Pattern | Example |
|------|---------|---------|
| Feature | `feat/<scope>/<short-description>` | `feat/auth/magic-link` |
| Bug fix | `fix/<scope>/<short-description>` | `fix/theme/color-const` |
| Chore / infra | `chore/<description>` | `chore/upgrade-flutter-3-19` |
| Release / hotfix | `hotfix/<version>` | `hotfix/1.4.1` |

- **Lowercase kebab-case only.** No slashes except the type prefix.
- Branch off `main`. Never branch off another feature branch.

---

## Conventional Commits

All commits **must** follow [Conventional Commits v1.0](https://www.conventionalcommits.org/):

```
<type>(<scope>): <short imperative description>

[optional body — wrap at 72 chars]

[optional footer(s) — BREAKING CHANGE:, Closes #123]
```

**Allowed types:** `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`

**Scope** = the package or app (`theme`, `monetization`, `demo`, `core`, etc.).

Examples:
```
feat(monetization): add CheckAccessUseCase
fix(demo): correct SwarmColors refs in theme_screen
docs(release): add RELEASE_STRATEGY.md
```

---

## One File per Commit

Each commit should touch **one logical unit** — typically one file or one cohesive change.  
This keeps `git bisect` useful and code review focused.  
Large features: stack small commits on a branch; squash only with team consent.

---

## Pull Requests

- **Always open as Draft** until CI is green and self-review is done.
- Promote to "Ready for Review" only when the PR is complete.
- PR title must match the commit message format.
- Every PR requires at least **one approving review** before merge.
- PRs that touch `packages/swarm_monetization` require Architect + Product Owner review.

---

## Coverage Gate

- **80% line coverage** is the minimum for all packages.
- CI blocks merge if coverage drops below 80% for the changed package.
- New code without tests will not be merged.

---

## Code Quality Rules

| Rule | Enforcement |
|------|-------------|
| No `dynamic` types | `analysis_options.yaml` → `avoid_dynamic_calls` |
| No `print` / `debugPrint` in production code | Linter rule `avoid_print` |
| No hardcoded strings (UI copy) | Use l10n ARB files; linter `no_literal_strings` |
| No hardcoded colours / dimensions | Use `SwarmColors`, `SwarmSpacing`, `SwarmRadius` |
| `TODO`s must reference a ticket | `// TODO(finn): GH-123 — remove after migration` |

---

## Prefer Packages Over Writing Code

Before writing a utility from scratch:

1. Check if `swarm_core`, `swarm_theme`, or `swarm_ui` already has it.
2. Check [pub.dev](https://pub.dev) — prefer packages with >99% health score, maintained in the last 12 months.
3. Only write it yourself if no suitable package exists **or** the dependency cost outweighs the benefit.

> Rule of thumb: if it's more than 20 lines of general utility code, it probably belongs in a package.
