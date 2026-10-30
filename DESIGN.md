---
name: NeoTech Competitive Quiz
colors:
  surface: '#f8f9ff'
  surface-dim: '#d2dbe9'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eef4ff'
  surface-container: '#e6eefd'
  surface-container-high: '#e0e9f7'
  surface-container-highest: '#dae3f1'
  on-surface: '#131c26'
  on-surface-variant: '#414751'
  inverse-surface: '#28313c'
  inverse-on-surface: '#e9f1ff'
  outline: '#717782'
  outline-variant: '#c1c7d2'
  surface-tint: '#0061a4'
  primary: '#0061a4'
  on-primary: '#ffffff'
  primary-container: '#5a9fe8'
  on-primary-container: '#00355d'
  inverse-primary: '#9fcaff'
  secondary: '#5f5e5e'
  on-secondary: '#ffffff'
  secondary-container: '#e5e2e1'
  on-secondary-container: '#656464'
  tertiary: '#006c48'
  on-tertiary: '#ffffff'
  tertiary-container: '#4aad80'
  on-tertiary-container: '#003b26'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d1e4ff'
  primary-fixed-dim: '#9fcaff'
  on-primary-fixed: '#001d36'
  on-primary-fixed-variant: '#00497d'
  secondary-fixed: '#e5e2e1'
  secondary-fixed-dim: '#c8c6c5'
  on-secondary-fixed: '#1c1b1b'
  on-secondary-fixed-variant: '#474646'
  tertiary-fixed: '#93f6c4'
  tertiary-fixed-dim: '#77d9a9'
  on-tertiary-fixed: '#002113'
  on-tertiary-fixed-variant: '#005236'
  background: '#f8f9ff'
  on-background: '#131c26'
  surface-variant: '#dae3f1'
typography:
  display-hero:
    fontFamily: Outfit
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.03em
  headline-lg:
    fontFamily: Outfit
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Outfit
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Outfit
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  title-md:
    fontFamily: Outfit
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Manrope
    fontSize: 17px
    fontWeight: '500'
    lineHeight: 26px
  body-md:
    fontFamily: Manrope
    fontSize: 15px
    fontWeight: '500'
    lineHeight: 22px
  body-sm:
    fontFamily: Manrope
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  label-lg:
    fontFamily: Manrope
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Manrope
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Manrope
    fontSize: 11px
    fontWeight: '700'
    lineHeight: 14px
    letterSpacing: 0.04em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-sm: 0.75rem
  margin: 1.25rem
  margin-sm: 1rem
  space-2xs: 0.125rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
  space-2xl: 3rem
---

## Brand & Style
The design system establishes a premium, polished neo-modern tech aesthetic engineered for real-time mobile knowledge battles. It merges the focused clarity of an engineering utility with the friction-free, tactile pacing of competitive gaming.

The brand tone is sharp, intelligent, and composed. The interface removes visual noise to prioritize cognitive speed, rapid readability, and decisive interactions. High-contrast typography pairs with soft atmospheric surfaces to produce a high-end digital arena where competitors test and prove technical mastery under time constraints.

## Colors
The palette balances luminous cool-spectrum surfaces with authoritative dark focal anchors.

- **Primary (`#5A9FE8`):** Serves as the active digital signature. Used for active match states, timer rings, player avatars, streak progressions, and focused UI elements.
- **Secondary (`#111111`):** Grounds primary interactions. Applied to authoritative calls to action, high-contrast headline text, and decisive primary tap zones.
- **Tertiary (`#4CAF82`):** Communicates affirmative quiz responses, score increments, and successful match resolutions. Paired with a functional error accent (`#E57373`) for countdown urgency and incorrect answer confirmations.
- **Neutral (`#5B6470`):** Powers secondary data fields, metadata labels, category descriptions, and leaderboard statistics.
- **Canvas & Surface Tier:**
  - Root Canvas: `#FFFFFF` and atmospheric soft backdrop `#F4F8FE`.
  - Highlight / Card Surface: `#DCEBFB` for elevated containers and dynamic opponent cards.
  - Structural Border: `#E3EAF3` defining surface perimeters with hairline precision.

## Typography
The typography couples the geometric balance of **Outfit** for structural headings and scoreboards with the high-legibility architecture of **Manrope** for quiz prompts and technical code snippets.

- **Headlines (Outfit):** Deliver immediate clarity during split-second decision-making. Kerning is tightened slightly at large scales to preserve visual density on mobile viewports.
- **Body & Numerical Readouts (Manrope):** Maintain crisp distinction between technical notation, symbols, and fast-paced question prompts.
- Numerical statistics, score feeds, and countdown timers utilize tabular figures (`font-variant-numeric: tabular-nums`) to prevent layout shift during gameplay loops.

## Layout & Spacing
The layout uses a single-column, fluid mobile grid configured for high-speed touch interactions.

- **Grid Architecture:** Standard mobile viewports operate on a 4-column dynamic grid with a `1.25rem` (`20px`) lateral margin and `1rem` (`16px`) gutters. On ultra-compact screens (<360px), margins scale to `1rem` and gutters down to `0.75rem`.
- **Vertical Spacing Rhythm:** Component spacing follows an 8pt base grid. Compact internal elements use `0.25rem` and `0.5rem`, while standard separation between question stems, option cards, and battle status badges utilizes `1rem` to `1.5rem`.
- **Ergonomic Safe Zones:** Primary action triggers and answer pads reside within the natural lower 40% thumb reach zone. All interactive components maintain a strict minimum target bounding box of 48px by 48px.

## Elevation & Depth
Elevation is constructed via ambient, color-tinted light and crisp, low-contrast structural outlines rather than heavy skeuomorphic drop shadows.

- **Resting Layer:** Interactive cards sit against the `#F4F8FE` canvas with a solid white (`#FFFFFF`) or pale blue (`#DCEBFB`) surface fill, reinforced by a 1px perimeter border rendered in `#E3EAF3`.
- **Ambient Shadow Lift:** Floating battle cards, bottom drawers, and live duel modals utilize a tinted ambient bloom:
  - Card Shadow: `0 4px 20px -2px rgba(90, 159, 232, 0.08), 0 2px 6px -1px rgba(17, 17, 17, 0.04)`
  - Active Modal Shadow: `0 12px 32px -4px rgba(90, 159, 232, 0.16), 0 4px 12px -2px rgba(17, 17, 17, 0.06)`
- **Depth Deprecation:** Flat surface borders increase contrast to `#5A9FE8` during focus, replacing elevated z-axis shifts with high-clarity boundary luminescence.

## Shapes
A roundedness value of `2` provides standard radii of `0.5rem` (`8px`), with `rounded-lg` resolving to `1rem` (`16px`) and `rounded-xl` resolving to `1.25rem` (`20px`).

- **Question and Duel Containers (`rounded-xl`):** Card enclosures use a calibrated 20px radius, striking an intentional balance between structural engineering precision and accessible, approachable mobile ergonomics.
- **Badges and Indicators (`rounded-lg`):** Category tags, difficulty labels, and live score trackers adopt a clean 16px radius.
- **Pill Primitives (`rounded-full`):** High-priority interactive triggers, global battle progress indicators, and circular avatar wrappers use fully rounded pill geometries.

## Components

### Buttons
- **Primary Action (CTA):** Solid `#111111` container, white text, pill-shaped geometry (`border-radius: 9999px`), 52px height. Resting state features no border; active tap triggers a 0.98 scale transition.
- **Secondary Action:** Transparent or `#F4F8FE` fill with a 1.5px border in `#5A9FE8` or `#E3EAF3`, text in `#111111`, 48px height.
- **Duel Option Triggers:** 56px minimum height, white fill with `#E3EAF3` outline, 20px radius. Transitions dynamically to `#4CAF82` (success) with crisp white text, or `#E57373` (incorrect) on response resolution.

### Chips & Badges
- **Status & Streak Pills:** `#DCEBFB` background with `#5A9FE8` typography and line icons.
- **Difficulty Indicators:** 24px height, uppercase `label-sm` typography, padding `0.25rem 0.625rem`.

### Quiz Option Lists
- Option items stack vertically with `0.75rem` (`12px`) spacing.
- Each option contains an indexed geometric key (`A`, `B`, `C`, `D`) framed inside an interior circular badge (`28px`), shifting from `#F4F8FE` neutral to filled state on selection.

### Form Inputs & Code Blocks
- **Input Fields:** 48px height, `#FFFFFF` surface, 1px `#E3EAF3` border, 12px corner radius. Focus states apply a crisp 1.5px `#5A9FE8` ring without dirtying the interior fill.
- **Code Syntax Cards:** Nested inside question prompts using a subdued `#F4F8FE` backdrop, 12px inner radius, mono typography, and an `#E3EAF3` dividing boundary.

### Cards
- **Battle Arena Cards:** Dual-player split card layout with `#DCEBFB` or `#FFFFFF` fills, 20px corner radius, and subtle atmospheric cyan-tinted shadow.
- **Summary Cards:** Clean white canvas, hairline boundary `#E3EAF3`, containing player match statistics, accuracy rings, and XP gains.

### Battle Timers & Progress Bars
- Linear timers utilize a continuous 8px pill track in `#E3EAF3` with an active fill in `#5A9FE8`. Transition to `#E57373` occurs automatically at 20% remaining threshold.
