---
name: 04-polish-ui
description: Audits and refactors static UI design tokens, typography, contrast, 4pt spacing, concentric radii, and OKLCH gradients without changing logic. Use when polishing visual design.
---

# Mission: UI Audit & Systematic Visual Polish

Audit this codebase and apply a strict visual polish grounded in canonical rules of typography, UI fundamentals, and OKLCH gradients.

## Scope & Strict Guardrails
- **Styles and tokens only**: Do not modify features, business logic, copywriting/text, routing, or functional page structure.
- **Do not change the font family**: Improve typography strictly via hierarchy, sizes, weights, line height, tracking, opacity, and spacing.
- **N/A rule (Anti-invention)**: Before applying a rule, verify that the element or pattern actually exists in the app (e.g., dark mode, gradients, nested cards). If it does not exist, mark the rule `N/A` with a one-line justification and do not implement it. Never invent screens, components, or decorative effects to satisfy a rule.
- **Git safety**: Work locally in the workspace only. Never run `git commit`, `git push`, or deploy without explicit approval.

---

## STEP 0 — CODEBASE AUDIT & PLAN (DO NOT MODIFY ANY FILE)

Before writing or modifying a single line of code, inspect the project and produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** containing:

1. **Technical mapping**:
   - Detected stack (framework, UI library, styling system: Tailwind / CSS Variables / CSS Modules / SCSS / etc., light/dark theme handling).
   - Exact location of current design tokens (font sizes, `line-height`, `letter-spacing`, text and surface colors, spacing, `border-radius`, shadows, gradients).
2. **Existing UI defects**:
   - Concrete list of components, screens, and files showing visual inconsistencies against the 15 rules below (e.g., hardcoded grays, off-grid spacing, non-concentric nested radii, weak typographic hierarchy, muddy RGB gradients, accent color overuse).
3. **Rule-by-rule mapping (1 to 15)**:
   - For each rule, report in a table:
     - **Status**: `Applicable` or `N/A` (with justification)
     - **Targeted files / tokens / components**
     - **Current value → Target value**
     - **Watch-outs** (e.g., impact on WCAG AA contrast or light/dark themes)

**MANDATORY STOP GATE**: Present this implementation plan and wait for explicit approval before touching code.

---

## DESIGN RULES TO APPLY (CANONICAL VALUES)

Always prioritize centralized updates to design tokens / global variables before adjusting individual components. Apply phases in the following order once approved:

### PHASE 1 — TYPOGRAPHY (Top Priority)
1. **Visual hierarchy**: Clearly differentiate text importance via size and weight to guide attention. One single primary focal typographic level per screen or view.
2. **Tracking (`letter-spacing`)**:
   - Headings `>= 32px` (2rem+): `-0.02em`
   - Body text: `0em` (natural)
   - Small uppercase labels / overlines / badges (`uppercase`): `+0.08em`
   *(Apply these values strictly and uniformly everywhere).*
3. **Line height (`line-height`)**:
   - Headings: `1.1` (larger text gets tighter line height)
   - UI body text: `1.5`
   - Long-form / reading paragraphs: `1.6` acceptable
4. **Opacity instead of a fragmented gray palette**:
   - Replace scattered arbitrary grays with a single base text color (`foreground`: ink/black in light theme, white in dark theme) modulated by opacity:
     - `100%`: primary text / priority headings
     - `87%`: important standard body copy
     - `60%`: secondary text / metadata
     - `38%`: disabled states only — **never** for readable text (fails WCAG AA contrast).
5. **Semantic contrast tiers**: Structure text colors into clear semantic tiers (`primary` / `secondary` / `tertiary` or `muted`) rather than a single flat color.
6. **Typographic proximity**: Group related elements closely (title + subtitle, label + value) and separate distinct groups with whitespace alone, removing unnecessary borders or dividers when spacing suffices.

### PHASE 2 — UI FUNDAMENTALS & SPATIAL SYSTEM
7. **Concentric radii (`border-radius`)**: For any rounded element nested inside a rounded container, apply the formula:
   `inner_radius = max(0, outer_radius - padding)`
   *(Example: `24px` container with `16px` padding → `8px` inner element).*
8. **4-point spacing grid**: Align all `padding`, `margin`, and `gap` values to multiples of `4px` (`4, 8, 12, 16, 20, 24, 32, 40, 48...`). Fix arbitrary off-grid values (e.g., `10px`, `14px`, `18px`, `22px`).
9. **3-layer depth**: On elevated surfaces (cards, modals, popovers, relevant floating buttons), replace generic flat shadows with a structured combination:
   - Soft, diffuse ambient shadow
   - Tighter contact shadow
   - Subtle hairline edge / border to separate the contour
10. **Surface elevation (especially in dark mode)**: Define explicit levels (`base` → `surface/primary` → `elevated` → `overlay`). In dark mode, make closer surfaces progressively lighter to establish hierarchy without stacking heavy shadows.
11. **60 : 30 : 10 color balance**: Rationalize chromatic roles before aesthetic tweaks:
    - `60%` dominant color (background / canvas)
    - `30%` secondary color (cards, panels, structure)
    - `10%` accent color (primary actions and critical callouts only)
12. **Interactive & focus states**: Standardize `:hover`, `:active`, and an accessible `:focus-visible` ring across all interactive elements (never `outline: none` without a visible alternative).
13. **Reading comfort & numbers**: Cap long paragraphs at `60ch–75ch`, apply `text-wrap: balance` to headings, and `font-variant-numeric: tabular-nums` to tables, prices, counters, and stats.
14. **Touch ergonomics & inputs**: Ensure generous hit areas (`>= 44×44px` on mobile, including extended hit areas) and font size `>= 16px` on mobile input fields.

### PHASE 3 — GRADIENTS (Only If Already Present)
15. **OKLCH interpolation**: Convert existing gradients from RGB to OKLCH to avoid muddy gray midpoints, **without changing start/end colors** and **without creating new gradients**.
    - CSS: `linear-gradient(to right, #A, #B)` → `linear-gradient(in oklch to right, #A, #B)` (same for `radial-gradient` / `conic-gradient` or Tailwind v4 OKLCH modifier where applicable).
    - If no gradient exists in the project, mark this rule `N/A`.

---

## EXECUTION & FINAL VERIFICATION

1. **Before modifying any code** (once the plan is approved): if the dev server can be started, capture **BEFORE** screenshots of the main screens (in light and dark mode if both exist) via the integrated browser (or via Playwright / local browser).
2. **Implementation**: Cleanly apply Phases 1, 2, then 3. Verify that build, linter, and typechecking pass with no regressions.
3. **Visual & accessibility QA**:
   - Capture **AFTER** screenshots on the exact same screens and states.
   - Verify **WCAG AA** contrast (`>= 4.5:1` normal text, `>= 3:1` large headings) for `87%` and `60%` tiers against the app's real backgrounds; confirm no readable text uses `38%`.
   - Verify no concentric radius causes visual clipping/overflow, spacing adheres to the 4pt grid, and OKLCH gradients preserve their original hues.
4. **Final deliverable**: Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** containing:
   - Rule-by-rule final table (`Done` / `Partial` / `N/A` + reason)
   - `Before → After` tokens table
   - Complete list of modified files
   - Before / After comparison screenshots
   - Wait for explicit instructions before any commit.