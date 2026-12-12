---
name: 06-audit-perf
description: Measures and optimizes frontend web performance and Core Web Vitals (LCP, INP, CLS, JS bundle size, images, fonts, request waterfalls, and memory leaks) without altering UI or behavior. Use for client-side speed optimization. Do not use for database indexing or security audits.
---

# Mission: Frontend Performance Audit & Optimization (Core Web Vitals)

Measure and optimize client-side performance (LCP, INP, CLS, JS bundle size, and network smoothness) without altering design or functionality.

## Strict Rules & Guardrails
- **Measure before optimizing**: No blind optimizations or premature micro-optimizations (do not wrap every component in `React.memo`/`useMemo`/`useCallback` without a proven rendering bottleneck).
- **Zero visual or functional regression**: UI appearance and existing micro-interactions must remain intact.
- **N/A rule**: If a category does not apply to the project (e.g., no heavy images, no long lists), mark it `N/A` in one line.
- **Git safety**: Never commit or push without explicit approval.

---

## STEP 0 — BASELINE MEASUREMENT & OPTIMIZATION PLAN (DO NOT MODIFY ANY FILE)

Inspect the codebase (and run a production build + inspection in the integrated browser (or via Playwright / local browser) if possible) to produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** containing:
1. **Measured baseline**: Main chunk/bundle sizes, total transferred weight on key screens, slow or waterfall requests, console errors.
2. **5-axis audit** (with exact files and expected gains):
   - **Images & Media (LCP / CLS)**: Unoptimized formats (heavy PNG/JPG vs. WebP/AVIF), missing dimensions (`width`/`height` or `aspect-ratio` causing CLS), missing priority (`priority` / `fetchpriority="high"`) on the hero LCP image, missing `loading="lazy"` below the fold.
   - **JS Bundle & Splitting**: Heavy dependencies imported globally, heavy components not lazy-loaded (`dynamic import` / lazy loading: editors, charts, PDFs, complex modals), unnecessarily high client boundaries (e.g., `'use client'` too high in the Next.js tree), imports blocking tree-shaking.
   - **Fonts & Critical Resources**: Render-blocking font loading, `font-display: swap`, unused font weights loaded, render-blocking third-party scripts.
   - **Network & Data Fetching**: Sequential request waterfalls replaceable with `Promise.all` or preloading, over-fetched payloads, missing debounce on search/filter inputs.
   - **Runtime & Memory (INP)**: Identified expensive re-renders, memory leaks (`useEffect`, `EventListener`, `setInterval`, `ResizeObserver` missing cleanup), long lists (> 200 visible items) needing pagination or virtualization.

**MANDATORY STOP GATE**: Present this impact-prioritized plan and wait for explicit approval before editing code.

---

## EXECUTION & FINAL VERIFICATION
1. Apply the approved optimizations.
2. Re-run the production build, typecheck, linter, and verify the main screens in the integrated browser (or via Playwright / local browser).
3. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** comparing **Before vs. After** (bundle size, request count, asset weight, CLS/LCP/INP fixes) and the list of modified files.
