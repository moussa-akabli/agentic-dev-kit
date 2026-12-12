---
trigger: glob
globs: "**/*.tsx, **/*.jsx, **/*.vue, **/*.svelte, **/*.html, **/*.css, **/*.scss"
description: Standing UI, typography, spacing, accessibility, and motion rules when creating or editing frontend components.
---

# Standing UI Rules (Frontend)

- **Tokens first**: Use existing theme design tokens/variables exclusively. No arbitrary hardcoded hex colors or grays.
- **4pt grid & concentric radii**: Keep all spacing (`padding`, `margin`, `gap`) in multiples of `4px`. For nested rounded elements, apply concentric radii: `inner_radius = max(0, outer_radius - padding)`.
- **Typography**: Do not change the font family. Keep headings tight (`line-height: 1.1`, `letter-spacing: -0.02em` at `32px+`, `text-wrap: balance`), body `line-height: 1.5`, uppercase labels `letter-spacing: +0.08em`, long paragraphs capped at `60ch–75ch`, and numbers/tables in `tabular-nums`.
- **Contrast & hierarchy**: Use semantic levels (`primary` / `secondary` / `muted`) meeting **WCAG AA** (`>= 4.5:1` normal text, `>= 3:1` large headings). Reserve `38%` opacity strictly for disabled states.
- **Ergonomics & accessibility**: Visible `:hover`, `:active`, and `:focus-visible` states on every interactive element (never `outline: none` without an accessible alternative), touch targets `>= 44×44px`, and inputs `>= 16px` on mobile.
- **Motion & gradients**: Keep animations short (`120–300ms`), GPU-only (`transform`, `opacity`), interruptible, and respecting `@media (prefers-reduced-motion: reduce)`. Gate mouse hover effects under `@media (hover: hover) and (pointer: fine)`. Use `in oklch` on CSS gradients.