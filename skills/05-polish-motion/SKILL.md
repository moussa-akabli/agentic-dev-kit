---
name: 05-polish-motion
description: Audits and adds restrained, accessible, GPU-accelerated micro-interactions and motion polish (skeleton-to-content, input feedback, empty states, tactile feedback, interruptible transitions, prefers-reduced-motion). Use after static UI polish is finalized. Do not use for static layout, color, or typography redesigns.
---

# Mission: Audit & Implementation of Restrained Micro-Interactions (Motion Design)

Improve the perceived smoothness and tactile quality of this application by adding thoughtful, purposeful micro-interactions **without ever cluttering the UI, altering the static design, or slowing down the user**.

## Guiding Principles & Guardrails
- **Purpose over decoration**: An animation must clarify a state change, loading transition, or action confirmation. **Never try to implement the entire catalog**: select only **4 to 7 interactions** genuinely suited to the nature of the application (crisp and fast for a productivity tool; slightly more expressive on a landing page).
- **Strict N/A rule**: Never invent features (theme toggle, multi-select, stepper, rich text editor) just to attach an animation.
- **Interruptibility & speed**: Every animation must be immediately interruptible (restarting smoothly from the current state if the user changes intent) and fast: micro-interactions `120–200ms`, UI transitions `200–300ms`, exits slightly faster than entrances.
- **Mandatory accessibility**: Strictly respect `@media (prefers-reduced-motion: reduce)` to disable motion or replace it with simple fades. Every gesture or long-press interaction must keep a standard keyboard/click alternative (WCAG 2.2).
- **Mobile vs. Desktop**: Scope cursor-driven effects strictly to `@media (hover: hover) and (pointer: fine)`. Never fight native browser scroll physics.
- **Performance & dependencies**: Animate only GPU-composited properties (`transform`, `opacity`, `clip-path`), zero layout shift (CLS), 60 fps target. Prefer **native CSS** (or View Transitions API) or the already-installed library. Never install a new dependency without explicit approval in the plan.
- **Git safety**: Do not alter business logic and never commit or push without explicit approval.

---

## STEP 0 — AUDIT & SELECTION (DO NOT MODIFY ANY FILE)

Inspect the codebase and produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** containing:
1. **App profile & animation stack**: App type (dashboard/productivity, e-commerce, landing, etc.), libraries already installed (`motion` / `framer-motion`, `gsap`, `tailwindcss-animate`, View Transitions, pure CSS...).
2. **Reasoned selection**: From the catalog below, state for each relevant item:
   - **Verdict**: `Selected (Phase 1 — Foundation)` / `Selected (Phase 2 — Contextual)` / `Rejected (Bloat or N/A)` with a 1-line justification
   - **Exact target components & files**
   - **Technical approach, durations, and curves (easings/springs)**

**MANDATORY STOP GATE**: Wait for explicit approval of the plan before modifying any code.

---

## INSPIRATION CATALOG (FILTER STRICTLY BY APP FIT)

### Priority Foundation (High UX Impact, Low Overhead)
1. **Tactile button press**: Subtle press scale (`scale(0.97–0.98)`) with crisp spring/return to `1.00` on action buttons.
2. **Skeleton-to-content transition**: Placeholders crossfade smoothly into real content **within identical bounds** (*same bounds, zero layout shift* — zero height jump when data arrives).
3. **Real-time input feedback**: In critical forms (e.g., password creation), progressive live visual validation while typing without ever blocking user input.
4. **Animated empty-state transition**: When the last item in a list disappears, the empty state smoothly takes its place (`~200ms` exit, `~220ms` enter) without a harsh white flash.
5. **Sliding tab indicator**: Tab or segmented-control indicator that slides smoothly (position + width animated together).
6. **Icon morphing**: Smooth transition between two icon states (menu/close, chevron, play/pause, copy/check, plus/minus) instead of an abrupt swap.
7. **Surface entrances/exits**: Smooth entrances/exits (`4–8px` + `scale(0.98)` + `opacity`) on existing modals, popovers, dropdowns, and toasts.

### Contextual (Only If the Component/Flow Already Exists)
8. **Animated theme switching**: If a light/dark toggle exists, reveal the new theme radiating from the clicked button center (e.g., View Transitions API with clean fallback).
9. **Connected progress indicators**: In an onboarding/stepper flow, continuous visual link between completed and upcoming steps.
10. **Number counter**: Fast, smooth counting (`<= 500ms`) on key KPIs, strictly paired with `font-variant-numeric: tabular-nums`.
11. **Expanding cards**: Card that opens from its initial position without losing list context.
12. **Expanding icon button**: Compact button that expands on hover **and keyboard `:focus-visible`** to reveal its label without shifting neighboring layout.
13. **Directional slide**: In a stepper/carousel, enter from the right when advancing and from the left when going back.
14. **Animated sorting / filtering**: Position transition (FLIP) when the order of a short list changes.
15. **Smooth drag & drop / Multi-selection stacking**: Sibling items part smoothly while dragging; in multi-select, items stack into a compact pile with a count badge.
16. **Animated undo**: Smooth removal that returns smoothly to its original position when clicking "Undo".
17. **Swipe-to-action (mobile/lists)**: Action progressively reveals during drag and snaps (*drag, reveal, snap*), cancelable by swiping back, paired with an accessible alternative button.
18. **Hold-to-confirm (critical destructive actions)**: `~1.2s` hold with progressive fill (releasing early cancels), **always paired with an accessible keyboard / no-hold alternative**.
19. **Selection-aware floating toolbar**: On an existing rich text editor, toolbar anchored cleanly to selection bounds without obscuring selected text.

### Rare Bonuses (Use Sparingly — Landing Pages / Major Milestones Only)
20. **Magnetic CTA**: Subtle pull toward cursor (`<= 6–8px`), max 1 primary desktop CTA; avoid in dashboards/forms.
21. **Mouse spotlight**: Very subtle radial glow (`120px`, low opacity) on dark cards, desktop only.
22. **Particle burst feedback**: Brief celebratory burst (`~360ms`) reserved strictly for a single major milestone (e.g., onboarding completion), never on routine clicks, disabled under `prefers-reduced-motion`.

*(Note: do not implement custom "elastic overscroll" on the web, as it breaks native browser scrolling).*

---

## FINAL VERIFICATION
- Verify that build, lint, and typecheck pass.
- Test key interactions on **desktop and mobile** in the integrated browser (or via Playwright / local browser):
  - slow loading (zero jump on skeleton → content);
  - mid-gesture cancellation (early release on hold-to-confirm, swipe-back cancellation);
  - keyboard navigation (`Tab` / `:focus-visible`);
  - `prefers-reduced-motion: reduce` emulation;
  - rapid repeated clicks (interruptibility test) and zero CLS.
- Summarize in a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)**: implemented animations, rejected items (and why), chosen durations/easings, and modified files.