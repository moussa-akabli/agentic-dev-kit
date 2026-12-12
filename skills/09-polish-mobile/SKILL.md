---
name: 09-polish-mobile
description: Audits and refactors mobile app and mobile-first PWA ergonomics, thumb-zone layout, safe areas, keyboard avoidance, OS touch targets, native gestures, haptics, Dynamic Type accessibility, offline states, and 60/120fps list performance. Use for React Native, Expo, Flutter, iOS, Android, or mobile-first PWA projects. Do not use for desktop-only web apps or backend APIs.
---

# Mission: Mobile Ergonomics Audit & Polish (Native Apps & Mobile-First PWAs)

Audit this mobile application (or mobile-first PWA) to align its ergonomics, accessibility, network resilience, and smoothness with native iOS (HIG) and Android (Material 3) standards.

## Scope & Strict Guardrails
- **Mobile ergonomics, UI & rendering performance only**: Do not modify business logic, API contracts, or expected functional flows.
- **Strict N/A rule**: Tailor every rule to the actual stack (e.g., no native Haptics API on a pure PWA; `env(safe-area-inset-*)` in CSS vs. `SafeAreaView` in React Native / `SafeArea` in Flutter). Mark non-applicable items `N/A` with a 1-line justification.
- **Dependencies**: Never install any new library (e.g., `FlashList`, `Reanimated`, `expo-haptics`) without explicit approval in the plan.
- **Git safety**: Work locally only; never run `git commit` or `git push` without explicit approval.

---

## STEP 0 — MOBILE AUDIT & PLAN (DO NOT MODIFY ANY FILE)

Inspect the project and produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** containing:
1. **Mobile mapping**: Detected stack (React Native / Expo, Flutter, SwiftUI, Kotlin, Capacitor, or Web PWA), navigation (tabs, stack, drawer, sheets), current safe-area and keyboard handling.
2. **Ergonomic defects**: Screens where key actions fall outside the thumb zone, inputs covered by the virtual keyboard, undersized touch targets, clipped text under larger font scaling, unvirtualized lists.
3. **Rule-by-rule mapping (1 to 10)**: `Applicable` / `N/A`, impacted screens and files, proposed fix.

**MANDATORY STOP GATE**: Present this plan and wait for explicit approval before editing code.

---

## THE 10 MOBILE RULES TO APPLY

### 1. Thumb Zone Ergonomics
- Place primary navigation (Bottom Tab Bar, max 5 tabs) and primary actions in the lower half of the screen.
- Prefer **Bottom Sheets** (dismissible by swiping down) over centered modals whose close button is unreachable one-handed.

### 2. Safe Areas & Hardware Cutouts
- Strictly protect all interactive content from notches, Dynamic Island, status bars, and the Home Indicator (`SafeAreaView` / `useSafeAreaInsets` / `SafeArea` / `env(safe-area-inset-*)`), in both portrait and landscape orientations.

### 3. Virtual Keyboard Handling (Keyboard Avoidance)
- No active input field or primary submit button may be hidden behind the virtual keyboard.
- Allow dismissing the keyboard intuitively (tap outside or on scroll).
- Always specify the appropriate keyboard type and autocomplete hints (`email`, `numeric`, `tel`, `url`, `search`, `one-time-code`).

### 4. OS Touch Targets & Spacing
- Every interactive target must provide a touch area of at least **`44×44pt`** (iOS) / **`48×48dp`** (Android) — via `hitSlop` or extended padding when the visual icon is smaller.
- Maintain at least **`8pt`** spacing between adjacent targets to prevent accidental taps.
- On mobile web / PWA, keep `<input>` / `<select>` / `<textarea>` font sizes at **`>= 16px`** (prevents forced iOS auto-zoom).

### 5. Visual Clarity, 4pt Grid & Dark Mode
- One clear primary objective per mobile screen; avoid dense multi-column tables (convert to readable stacked cards).
- Follow the 4pt spacing grid, concentric radii, and **WCAG AA** contrast (including dark mode surface elevation tiers).

### 6. Native Gestures & Platform Conventions
- Preserve native back navigation (iOS swipe-back / Android back gesture) and use familiar patterns (*pull-to-refresh* on feeds, cancelable *swipe-to-action* paired with an accessible alternative button).
- Never fight native OS scroll physics.

### 7. Measured Haptic Feedback *(Native apps only — `N/A` on pure Web)*
- Add subtle, consistent haptic feedback strictly on key moments: `light` (toggle/selection), `medium` (significant confirmation), `success / warning / error` (critical action outcome). Never on scrolling or trivial taps.

### 8. Mobile Accessibility & Dynamic Type
- Support system font scaling (**Dynamic Type / Font Scaling** up to ~200%) without overlap or truncated text: avoid rigid fixed heights on buttons and cards containing text.
- Provide accessible labels (`accessibilityLabel` / `aria-label`) on all icon-only buttons and respect the system *Reduce Motion* preference.

### 9. Network Resilience & Mobile States
- Polish `loading` (same-height skeletons, zero layout jump), `empty` (guiding toward the first action), `error` (with a clear **Retry** button) states, and a non-blocking offline indicator if the app depends on connectivity.
- Ensure immediate visual/tactile feedback (`< 100ms`) on every interaction.

### 10. 60/120fps Smoothness & Memory
- Every dynamic long list must be virtualized (`FlashList`, tuned `FlatList`, `ListView.builder`, or web virtualization) — never use `ScrollView` + `.map()` on potentially long lists.
- Offload interactive animations to the UI thread / GPU and verify image sizing and caching.

---

## FINAL VERIFICATION
1. Run build, typecheck, linter, and existing tests.
2. Verify critical screens on a **small screen** (`375px` / iPhone SE) and a **large mobile screen** (simulator / emulator / mobile viewport in the integrated browser (or via Playwright / local browser)), with the keyboard open, dark mode enabled, and enlarged system font size.
3. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** summarizing: 10-rule status table (`Done` / `Partial` / `N/A`), modified files, and items left to verify on a physical device (e.g., haptics, physical notch).