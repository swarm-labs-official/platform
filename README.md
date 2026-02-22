# Swarm Platform

Production-grade Flutter + Melos monorepo powering the Swarm Labs app ecosystem.

---

## Overview

This repository is the single source of truth for all shared Flutter infrastructure at Swarm Labs. Every mobile App Team builds on top of what lives here.

```
platform/
├── packages/
│   ├── swarm_theme/    # Design tokens — colors, type, spacing, shadows, ThemeData
│   ├── swarm_core/     # Business logic — Result<T,E>, AppLogger, LocalStorage, exceptions
│   └── swarm_ui/       # Component library — 7 production-ready widgets
└── apps/
    └── demo/           # Swarm Components Explorer — living reference app
```

## Quick Start

### Prerequisites

| Tool | Version |
|------|---------|
| Flutter | ≥ 3.10.0 (stable channel) |
| Dart | ≥ 3.0.0 |
| Melos | ≥ 6.0.0 |

```bash
# Install Melos globally
dart pub global activate melos

# Bootstrap the monorepo (installs all package dependencies)
melos bootstrap

# Run all tests
melos run test

# Analyze all packages
melos run analyze

# Check formatting
melos run format
```

### Run the demo app

```bash
cd apps/demo
flutter run
```

---

## Packages

### `swarm_theme`

Design tokens and `ThemeData` factory.

```dart
import 'package:swarm_theme/swarm_theme.dart';

MaterialApp(
  theme: SwarmTheme.light(),
  darkTheme: SwarmTheme.dark(),
)
```

**Tokens:**

| Token class | What it provides |
|---|---|
| `SwarmColors` | `primary`, `secondary`, `error`, `success`, `warning`, neutral 50–900 |
| `SwarmTypography` | 15 type roles: display, headline, title, body, label (all sizes) |
| `SwarmSpacing` | `xs`(4) `sm`(8) `md`(16) `lg`(24) `xl`(32) `xxl`(48) |
| `SwarmRadius` | `sm`(4) `md`(8) `lg`(16) `full`(999) |
| `SwarmShadows` | `sm`, `md`, `lg` elevation box shadows |
| `SwarmTheme` | `light()` + `dark()` Material 3 `ThemeData` |

---

### `swarm_core`

Foundation utilities with no external dependencies beyond `shared_preferences`.

```dart
import 'package:swarm_core/swarm_core.dart';

// Result type — no exceptions in business logic
Result<User, AppException> fetchUser(String id) {
  try {
    return Ok(repository.getUser(id));
  } catch (e, st) {
    AppLogger.error('fetchUser failed', error: e, stackTrace: st);
    return Err(NetworkException('Could not load user'));
  }
}

// Pattern match results
switch (result) {
  case Ok(:final value):  showUser(value);
  case Err(:final error): showError(error.message);
}

// Typed local storage
await LocalStorage.init();         // call once in main()
await LocalStorage.setString('token', jwt);
final token = LocalStorage.getString('token');

// Structured logging (no print() anywhere)
AppLogger.info('App ready', name: 'main');
AppLogger.warn('Retry attempt 2', name: 'NetworkClient');
```

**Classes:**

| Class | Purpose |
|---|---|
| `Result<T, E>` / `Ok` / `Err` | Type-safe operation results |
| `AppLogger` | `dart:developer`-based structured logging |
| `LocalStorage` | Typed `SharedPreferences` wrapper returning `Result` |
| `AppException` | Base exception + `NetworkException`, `ValidationException`, `NotFoundException`, `UnauthorizedException` |

---

### `swarm_ui`

Seven production-ready, fully-tested Flutter widgets.

```dart
import 'package:swarm_ui/swarm_ui.dart';
```

#### `SwarmButton`

```dart
// All variants
SwarmButton(label: 'Save', onPressed: _save)                          // primary
SwarmButton(label: 'Cancel', variant: SwarmButtonVariant.secondary, …)
SwarmButton(label: 'Delete', variant: SwarmButtonVariant.destructive, …)
SwarmButton(label: 'Skip', variant: SwarmButtonVariant.ghost, …)

// All sizes: .sm, .md (default), .lg
SwarmButton(label: 'Small', size: SwarmButtonSize.sm, onPressed: …)

// States
SwarmButton(label: 'Loading', loading: true, onPressed: …)
SwarmButton(label: 'Disabled', onPressed: null)   // or disabled: true

// Full width + icons
SwarmButton(
  label: 'Upload', fullWidth: true,
  leadingIcon: const Icon(Icons.upload),
  onPressed: …,
)
```

#### `SwarmTextField`

```dart
SwarmTextField(
  label: 'Email',
  hint: 'you@example.com',
  errorText: _emailError,       // null = no error shown
  helperText: 'We never share your email',
  keyboardType: TextInputType.emailAddress,
  onChanged: _validateEmail,
  prefixIcon: const Icon(Icons.email_outlined),
)

// Password field — shows visibility toggle automatically
SwarmTextField(label: 'Password', obscureText: true)
```

#### `SwarmCard`

```dart
SwarmCard(
  padding: SwarmCardPadding.md,     // none / sm / md / lg
  header: Text('Card title'),
  footer: Row(children: [cancelBtn, saveBtn]),
  onTap: () => navigateToDetail(),  // optional — makes card tappable
  child: Text('Card content'),
)
```

#### `SwarmAvatar`

```dart
// Image with initials fallback
SwarmAvatar(imageUrl: user.photoUrl, name: user.fullName, size: SwarmAvatarSize.lg)

// Initials only (2 words → "VA")
SwarmAvatar(name: 'Vera Architect')  // → "VA"
SwarmAvatar(name: 'Finn')            // → "F"
```

Sizes: `xs`(24) `sm`(32) `md`(40) `lg`(56) `xl`(80)

#### `SwarmBadge`

```dart
SwarmBadge(count: 42)                        // count badge
SwarmBadge(count: 150, maxCount: 99)         // shows "99+"
SwarmBadge.dot(color: SwarmColors.success)   // status dot

// Positioned overlay
SwarmBadge.positioned(
  badge: SwarmBadge(count: 3),
  child: SwarmAvatar(name: 'Vera'),
)
```

#### `SwarmEmptyState`

```dart
SwarmEmptyState(
  icon: Icons.inbox_outlined,
  title: 'No messages',
  subtitle: 'When you receive messages, they\'ll appear here.',
  action: SwarmButton(label: 'Compose', onPressed: _compose),
)
```

#### `SwarmLoadingIndicator`

```dart
const SwarmLoadingIndicator()                     // inline, size 32
const SwarmLoadingIndicator(size: 48, label: 'Saving…')
SwarmLoadingIndicator.fullScreen(label: 'Loading')  // centered
```

---

## CI/CD

### CI Pipeline (every PR → `main`)

Six independent jobs — each appears as its own status check:

| Job | What it checks |
|---|---|
| `format` | `dart format --set-exit-if-changed .` |
| `analyze` | `dart analyze --fatal-infos` |
| `test` | `melos run test` (all packages, with coverage) |
| `test-demo` | `flutter test apps/demo/` |
| `build-android` | `flutter build apk --release` |
| `build-ios` | `flutter build ios --release --no-codesign` |

All jobs run on the `stable` Flutter channel via `subosito/flutter-action@v2`.

### CD Pipeline (merge to `main`)

Skeleton structure with clearly marked `TODO` steps for:
- Android AAB signing (keystore via GitHub Secrets)
- iOS IPA export (certificate + provisioning profile via GitHub Secrets)
- Firebase App Distribution upload

**Required secrets** (configure in Settings → Secrets and Variables → Actions):

| Secret name | Description | How to get it |
|---|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded `.jks` keystore | `base64 -i keystore.jks` |
| `ANDROID_KEY_ALIAS` | Key alias in the keystore | From `keytool -list -v` |
| `ANDROID_KEY_PASSWORD` | Key password | Set during `keytool -genkey` |
| `ANDROID_STORE_PASSWORD` | Keystore password | Set during `keytool -genkey` |
| `IOS_CERTIFICATE_BASE64` | Base64-encoded `.p12` distribution cert | Export from Keychain Access |
| `IOS_CERTIFICATE_PASSWORD` | `.p12` export password | Set during export |
| `IOS_KEYCHAIN_PASSWORD` | Temporary CI keychain password | Any secure random string |
| `IOS_PROVISIONING_PROFILE_BASE64` | Base64-encoded `.mobileprovision` | Download from Apple Developer Portal |
| `FIREBASE_ANDROID_APP_ID` | Firebase Android App ID | Firebase Console → Project Settings |
| `FIREBASE_IOS_APP_ID` | Firebase iOS App ID | Firebase Console → Project Settings |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | Service account JSON for uploads | Firebase Console → Service accounts |

---

## Branch Protection

`main` is protected:
- ✅ 2 approving reviews required
- ✅ Stale reviews dismissed on new commits
- ✅ All 6 CI status checks must pass
- ✅ Branch must be up to date before merge
- ✅ No force push
- ✅ No branch deletion

---

## Code Standards

- **Lints:** `very_good_analysis` — all packages, no exceptions
- **Types:** No `dynamic`. Everything is typed.
- **Logging:** `AppLogger` everywhere. `print()` is banned.
- **Null safety:** Dart 3.x null-safe throughout.
- **Docs:** Every public API has dartdoc. No undocumented public surface.
- **Imports:** Sorted — `dart:` → `flutter:` → `package:` → relative.
- **Files:** `snake_case`. Classes: `PascalCase`. Everything else: `camelCase`.
- **No hardcoded strings** in UI. Use constants or l10n (when added).

---

## Melos Scripts

```bash
melos run test           # All package tests with coverage
melos run analyze        # flutter analyze on all packages
melos run format         # dart format --set-exit-if-changed
melos run format:fix     # dart format (auto-fix)
melos run clean          # flutter clean all packages
```

---

## Team

| Handle | Role |
|---|---|
| `vera-swarm` | Architect |
| `cole-swarm` | DevOps |
| `finn-swarm` | Software Engineer |
| `raye-swarm` | Software Engineer |
| `zara-swarm` | Tester |
| `sam-swarm` | Product Owner |

---

*Built by Swarm Labs Platform Team. Questions? Open an issue.*

