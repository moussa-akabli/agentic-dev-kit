---
name: 08-audit-cro
description: Audits public landing pages, pricing, signup friction, in-app empty states/onboarding, and privacy-friendly funnel analytics instrumentation without inventing fake social proof. Use to improve conversion and user activation. Do not use for technical SEO or static token styling.
---

# Mission: Conversion (CRO), Onboarding & Analytics Instrumentation Audit

Audit the acquisition and activation journey of this application (landing page, pricing, signup, first screen after sign-in) to reduce friction, clarify the value proposition, and establish a clean analytics layer.

## Strict Rules & Guardrails
- **Absolute integrity (Zero fabrication / Zero dark patterns)**: NEVER invent fake testimonials, fake company logos, fake user counts, or fake urgency. If a social-proof or guarantee section is missing, note it in the plan with an optional placeholder clearly marked `[TO BE COMPLETED BY FOUNDER]` without publishing fabricated data.
- **Respect the design system**: Strictly reuse tokens, typography, and components already present in the project.
- **Privacy & legal**: Never send sensitive personal data (email, password, tokens, PII) in analytics events. Do not draft final legal documents; simply report missing legal pages/links.
- **N/A rule**: If the project has no public landing page, pricing, or public signup, mark those axes `N/A`.
- **Git safety**: Never commit or push without explicit approval.

---

## STEP 0 — CRO, ONBOARDING & ANALYTICS AUDIT (DO NOT MODIFY ANY FILE)

Inspect public pages, signup flow, pricing, and the first authenticated user screen, then produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** structured across 5 axes:
1. **"5-Second Clarity" (Landing / Hero)**: Does a visitor immediately understand what the product does, for whom, and what action to take? Spot technical jargon, vague headlines, competing or weak CTAs (*"Submit"*, *"Learn more"*), and propose concrete benefit-driven copy.
2. **Friction reduction (Signup, Forms & Pricing)**: Identify unnecessary signup fields, pricing ambiguities, unhelpful form errors, and missing factual reassurance near CTAs.
3. **Activation & empty states (In-App Onboarding)**: Audit what a brand-new user sees upon first login. Spot silent or confusing empty states and propose clear messages + 1 clear CTA guiding toward the first value-creating action.
4. **Minimalist analytics tracking plan**: Propose a small clean abstraction layer (e.g., `lib/analytics.ts`) ready to connect to a privacy-friendly tool (PostHog / Plausible / Umami or whichever is already installed) with **5 to 8 key funnel events maximum** (e.g., `cta_clicked`, `signup_completed`, `onboarding_completed`, `core_action_performed`, `upgrade_clicked`). Never install any SDK without explicit approval.
5. **Trust signals & legal hygiene**: Verify essential footer links (Contact, Privacy Policy, Terms / Legal Notice) and list what is missing.

**MANDATORY STOP GATE**: Wait for explicit approval (especially on any proposed copywriting changes and analytics tool choice) before modifying code.

---

## EXECUTION & FINAL VERIFICATION
1. Apply only the approved changes.
2. Walk through the entire funnel in the integrated browser (or via Playwright / local browser) (Landing → Signup → First empty screen → First key action) on desktop and mobile, verifying that analytics events fire cleanly (with a clean console/debug log mode when no analytics API key is configured locally).
3. Verify that build, lint, and typecheck pass.
4. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** containing: CRO & onboarding improvements applied (Before / After), implemented analytics event dictionary, modified files, and a list of marketing/legal items for the founder to complete manually.
