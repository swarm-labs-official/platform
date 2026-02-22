# Swarm Design System

> Designed by Noa — Platform UI/UX Designer
> For App Teams building on top of the Swarm Platform

---

## Personality

Swarm apps feel **alive, warm, and confident**. Not corporate. Not cold. Not generic.

Think: Duolingo's joy, Headspace's calm, Yazio's energy — combined with the precision of a modern productivity tool.

**In practice this means:**
- Rounded everything. Sharp corners feel aggressive and dated.
- Vibrant primary, warm neutrals, never pure black or pure white.
- Generous whitespace. Content breathes. Nothing is cramped.
- Animations that feel physical, not mechanical.
- Empty states have personality. Loading states don't feel like failure.

**What Swarm is NOT:**
- Not a default Flutter/Material app.
- Not corporate blue (`#2196F3`). Never.
- Not cold grey neutrals.
- Not flat and lifeless. Surfaces have depth.
- Not icon-heavy Material Design. We use Phosphor/Lucide — friendlier, rounder.

---

## Color

### The Decision: Violet

**Primary: `#7C3AED`** — Violet 600

**Why violet, not blue or coral?**

Violet is confident without being aggressive. It reads premium, modern, and tech-forward — but with a personality blue never has. It's used in apps like Linear, Notion, and Cron because it signals craft and care. The warm tones in violet also sit beautifully next to our warm amber secondary.

This is not purple — it's electric violet. High saturation, high contrast, instantly recognisable.

**Secondary: `#F59E0B`** — Amber 500

The complement to violet. Warm, energetic, optimistic. Used for highlights, active states, and celebration moments (streaks, achievements, purchase confirmations).

### Palette

```
PRIMARY FAMILY
┌─────────────────────────────────────────────────────────────────┐
│  Light      #A78BFA   ████████   Violet 400 — hover, tinted bg  │
│  Default    #7C3AED   ████████   Violet 600 — PRIMARY            │
│  Dark       #5B21B6   ████████   Violet 800 — pressed, deep      │
└─────────────────────────────────────────────────────────────────┘

SECONDARY FAMILY
┌─────────────────────────────────────────────────────────────────┐
│  Light      #FDE68A   ████████   Amber 200 — tinted surfaces     │
│  Default    #F59E0B   ████████   Amber 500 — SECONDARY           │
│  Dark       #D97706   ████████   Amber 600 — pressed             │
└─────────────────────────────────────────────────────────────────┘

SEMANTIC
┌─────────────────────────────────────────────────────────────────┐
│  Success    #10B981   ████████   Emerald 500                     │
│  Warning    #F59E0B   ████████   (same as secondary)             │
│  Error      #EF4444   ████████   Red 500                         │
│  Info       #3B82F6   ████████   Blue 500 (informational only)   │
└─────────────────────────────────────────────────────────────────┘

NEUTRALS — warm, never cold grey
┌─────────────────────────────────────────────────────────────────┐
│  50         #FAFAF5   ████████   Warm off-white surface          │
│  100        #F5F5EE   ████████   Light backgrounds               │
│  200        #E8E8DF   ████████   Borders, dividers               │
│  300        #D4D4C8   ████████   Disabled borders                │
│  400        #A8A89A   ████████   Placeholder text                │
│  500        #78786C   ████████   Secondary text                  │
│  600        #5C5C52   ████████   Body text                       │
│  700        #3D3D35   ████████   Primary text                    │
│  800        #2A2A23   ████████   Dark surfaces                   │
│  900        #1A1A15   ████████   Near-black                      │
└─────────────────────────────────────────────────────────────────┘

SURFACES
Light mode: background #F5F5EE, surface #FFFFFF (very slight warmth)
Dark mode:  background #1A1A15, surface #2A2A23
```

### Rules

- **Never** use pure `#000000` or `#FFFFFF`.
- Background in light mode: `#F5F5EE` — slightly warmer than white.
- Background in dark mode: `#1A1A15` — warm near-black, not cold.
- Text on violet primary: always white (`#FFFFFF`).
- Text on amber secondary: always dark (`#1A1A15`).

---

## Typography

### The Decision: Nunito

**Why Nunito?**

Nunito has rounded letterforms that feel human and approachable — exactly what Swarm's personality calls for. It's distinct from Roboto (which reads corporate) without being quirky or hard to read. It has excellent legibility at small sizes and looks great in both headings and body text. Used by Duolingo and many consumer-focused apps for exactly this reason.

Compare:
- **Roboto** — neutral, corporate, "every Android app"
- **Poppins** — geometric, trendy, slightly cold
- **Inter** — great for productivity tools, not quite warm enough
- **Nunito** ✅ — rounded, warm, human, readable at all sizes

Add to `pubspec.yaml`:
```yaml
dependencies:
  google_fonts: ^6.2.1
```

Use:
```dart
import 'package:google_fonts/google_fonts.dart';

final textTheme = GoogleFonts.nunitoTextTheme();
```

### Type Scale

| Role | Size | Weight | Usage |
|------|------|--------|-------|
| Display Large | 57 | 700 | Hero screens, splash |
| Display Medium | 45 | 700 | Section heroes |
| Display Small | 36 | 600 | Large feature headers |
| Headline Large | 32 | 700 | Page titles |
| Headline Medium | 28 | 700 | Section headers |
| Headline Small | 24 | 600 | Card titles |
| Title Large | 22 | 600 | App bar, modal titles |
| Title Medium | 16 | 600 | List items, card headers |
| Title Small | 14 | 600 | Labels, chip text |
| Body Large | 16 | 400 | Primary reading text |
| Body Medium | 14 | 400 | Secondary text |
| Body Small | 12 | 400 | Captions, helper text |
| Label Large | 14 | 700 | Button text |
| Label Medium | 12 | 700 | Badge text, tags |
| Label Small | 11 | 600 | Overlines, metadata |

**Rules:**
- Headlines: `fontWeight: 700` — Nunito's rounded forms look great bold.
- Body: `fontWeight: 400` — never go lighter than 400 for readability.
- Never use `fontStyle: italic` for UI text (reserve for quotes).
- Letter spacing: slightly tighter than default for headlines. Slightly looser for small labels.

---

## Spacing

Generous. Breathable. Never cramped.

| Token | Value | Use |
|-------|-------|-----|
| `xs` | 4px | Icon gaps, tiny spacing |
| `sm` | 8px | Compact padding, between related items |
| `md` | 16px | Standard padding (card content, list items) |
| `lg` | 24px | Section spacing, generous padding |
| `xl` | 32px | Large gaps, hero sections |
| `xxl` | 48px | Screen-level padding, major separations |

**Decision:** When in doubt, go one step more generous. Cramped feels broken. Airy feels polished.

**Screen edge margins:** `md` (16px) minimum. Prefer `lg` (24px) on full-screen content.

---

## Border Radius

Rounded everywhere. Sharp corners are not the Swarm brand.

| Token | Value | Use |
|-------|-------|-----|
| `sm` | 8px | Small inputs, compact chips |
| `md` | 12px | Cards, buttons, standard surfaces |
| `lg` | 20px | Modals, large cards, bottom sheets |
| `full` | 999px | Pills, avatars, badge, circular buttons |

**Overrides from v0.1.0:** `sm` was 4px (too sharp) → now 8px. `md` was 8px → now 12px. `lg` was 16px → now 20px.

**Rule:** Buttons are always `full` radius (pill shape) for small sizes, `md` for large widths. Cards use `md`. Modals use `lg`.

---

## Iconography

### The Decision: Phosphor Icons (`phosphor_flutter`)

**Why Phosphor, not Material Icons?**

Material Icons feel — Material. They immediately signal "this is a Flutter/Google app". Phosphor icons are:
- Rounder, friendlier
- Multiple weights (Thin, Light, Regular, Bold, Fill, Duotone)
- Consistent personality across every icon
- Much larger library with better coverage of modern UI needs

Add to apps:
```yaml
dependencies:
  phosphor_flutter: ^2.1.0
```

Use Regular weight for most UI. Use Fill for active/selected states.

```dart
PhosphorIconsRegular.bell        // inactive
PhosphorIconsFill.bell           // active/selected
```

**Never use** `Icons.` (Material) in new visual code. Legacy Material icons in existing components should be replaced in component reviews.

---

## Components Visual Language

### Buttons

- **Shape:** `BorderRadius.circular(SwarmRadius.full)` — always pill-shaped for sm/md. `SwarmRadius.lg` for full-width large buttons.
- **Padding:** generous — `horizontal: 24px` for md, `horizontal: 32px` for lg.
- **Primary:** violet fill, white text, soft `SwarmShadows.sm` elevation.
- **Hover/pressed:** 10% darker fill. Scale: `0.97` on press (add transform animation).
- **Loading:** spinner replaces label — same size, centred. Never shift layout.
- **Disabled:** `40% opacity`. Never change colour, just fade.

### Cards

- Background: surface colour (slightly off-white / dark surface).
- Border: `1px solid neutral-200` (light) / `neutral-800` (dark).
- Border radius: `SwarmRadius.md` → updated to 12px.
- Shadow: `SwarmShadows.sm` — always. Cards float slightly.
- Header/footer: `neutral-100` background tint, divider between.

### Text Fields

- Border: `1.5px solid neutral-300` at rest. `2px solid primary` on focus.
- Border radius: `SwarmRadius.md` (12px).
- Fill: `neutral-50` (warm off-white). Never pure white.
- Label: above the field, `labelMedium` weight, `neutral-700` colour.
- Error: `SwarmColors.error` border + `errorText` in `bodySmall` below.
- Focus ring: subtle glow `boxShadow: [BoxShadow(color: primary.withAlpha(40), blurRadius: 8)]`.

### Empty States

- **Always have an icon** — preferably Phosphor, at 64px.
- Icon colour: `neutral-300` (muted but visible).
- Title: `titleMedium`, centred, `neutral-700`.
- Subtitle: `bodyMedium`, centred, `neutral-500`.
- Action button: centred, primary variant, pill-shaped.
- Padding: generous — `xxl` on all sides.
- **No spinning loaders as empty states.** Empty ≠ loading.

### Loading States

Prefer **skeleton screens** over spinners for content areas.
Use `SwarmLoadingIndicator` (spinner) for:
- Button loading states
- Page-level loading (full screen, brief)
- Action loading (save, upload)

Use skeleton shimmer for:
- Feed/list content loading
- Image loading
- Profile pages

### Avatar

- Always circular. `shape: BoxShape.circle`.
- Initials fallback: `primary` background, white text, `Nunito Bold`.
- Size `xl` (80px): use for profile headers. Size `md` (40px): list items.

### Badge / Chip

- Full radius (pill). Always.
- Count badges: `primary` colour, white text, minimum 18px height.
- Status dots: 10px diameter, white ring border (2px).

---

## Motion

Keep it physical, not mechanical.

| Interaction | Duration | Curve |
|-------------|----------|-------|
| Button press | 100ms | `Curves.easeInOut` |
| Page transition | 300ms | `Curves.easeInOutCubic` |
| Bottom sheet slide | 350ms | `Curves.easeOutCubic` |
| Fade in | 200ms | `Curves.easeIn` |
| Expand/collapse | 250ms | `Curves.easeInOutCubic` |

**Rule:** If an interaction has no animation, it feels broken. If the animation is > 400ms, it feels slow. Stay in the 100–350ms range.

---

## Dark Mode

Not just inverted light mode — dark mode has its own personality.

- Background: `#1A1A15` — warm near-black. Feels like a candlelit room, not a void.
- Surface: `#2A2A23` — visible elevation from background.
- Primary: `#A78BFA` (lighter violet) — maintains vibrancy at low ambient light.
- Text: `#F5F5EE` (warm white) — easier on the eyes than pure white.
- Borders: `neutral-800` — just visible enough to define edges.
- Shadows: more subtle in dark mode — use `SwarmShadows.sm` only, never lg.

---

## Component Review Issues

The following GitHub issues have been opened for component visual improvements:

- **#[TBD]** `design: SwarmButton — update to pill shape, add press animation, generous padding`
- **#[TBD]** `design: SwarmCard — update radius to 12px, add sm shadow, warm surface`
- **#[TBD]** `design: SwarmTextField — add focus glow, warm fill, 12px radius`
- **#[TBD]** `design: SwarmEmptyState — switch to Phosphor icons, increase icon size`
- **#[TBD]** `design: SwarmLoadingIndicator — add skeleton shimmer variant`

Assign to Finn (buttons, inputs, cards) and Raye (avatar, badge, empty state, loading).

---

## Design Review Process

**Noa reviews every PR that touches visual code before merge.**

What Noa checks:
- [ ] Does it match the colour palette (violet primary, amber secondary, warm neutrals)?
- [ ] Is the border radius correct (8/12/20/999)?
- [ ] Is the spacing generous (never cramped)?
- [ ] Is Nunito applied via GoogleFonts?
- [ ] Are Phosphor icons used (not Material Icons)?
- [ ] Does it look polished in both light and dark mode?
- [ ] Would this look good in a pitch deck?

If any answer is no → request changes. Merge blocked until visual quality is met.

---

*Owner: Noa (Platform UI/UX Designer)*
*Last updated: 2026-02-22*
*For questions, ping Noa on the #design channel.*
