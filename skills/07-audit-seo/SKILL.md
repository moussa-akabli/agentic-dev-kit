---
name: 07-audit-seo
description: Audits and implements technical SEO, social sharing metadata (OpenGraph/Twitter), semantic HTML, robots.txt, sitemap.xml, and truthful JSON-LD structured data for Google and AI search (GEO) on public pages while keeping private routes noindex. Do not use for marketing copywriting.
---

# Mission: Technical SEO, Social Sharing & GEO (AI Search) Audit & Implementation

Make the public pages of this application cleanly indexable, richly shareable on social networks, and clearly understandable by both traditional search engines (Google) and AI answer engines (GEO).

## Strict Rules & Guardrails
- **Public vs. Private separation (N/A rule)**: Apply indexing optimizations ONLY to public pages. Private areas (`/dashboard`, `/app`, `/admin`, `/settings`, `/api`, authenticated routes) must be explicitly excluded from indexing (`noindex` / `robots.txt`). If the application is 100% private behind authentication, mark public sections `N/A` and configure only the technical baseline (title, favicon, `robots.txt`, error pages).
- **Zero spam & zero fabricated data**: Never invent fake customer reviews (`AggregateRating`), fake ratings, keyword stuffing, or doorway pages. Structured data must reflect only real content visible on the page.
- **Do not change business logic or visual design**.
- **Git safety**: Never commit or push without explicit approval.

---

## STEP 0 — SEO/GEO AUDIT & PLAN (DO NOT MODIFY ANY FILE)

Inspect routes, layouts, metadata, and public content, then produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** covering:
1. **Route mapping**: Clear list of `Public (to index)` vs. `Private (to block)` routes.
2. **Point-by-point audit** (`Current → Target` or `N/A`):
   - **Unique metadata**: `<html lang="...">`, unique descriptive `<title>` per page (50–60 chars), unique `<meta name="description">` (140–160 chars), clean `canonical` URLs (using a base URL from an environment variable).
   - **Social sharing (OpenGraph & Twitter Cards)**: `og:title`, `og:description`, `og:type`, `og:url`, `og:image` (1200×630 format), `twitter:card` (`summary_large_image`), plus favicon set (`icon`, `apple-touch-icon`, `manifest.webmanifest`).
   - **Crawlability & HTTP statuses**: Clean `robots.txt`, dynamically or build-generated `sitemap.xml` (including valid public routes only), genuine `404` and `500` pages returning proper HTTP status codes.
   - **Semantic HTML & links**: Single `<h1>` per page, logical `h1 → h2 → h3` heading hierarchy, landmark tags (`<header>`, `<nav>`, `<main>`, `<footer>`, `<article>`), descriptive `alt` attributes on informative images (`alt=""` on decorative ones), real `<a href>` elements for crawlable navigation.
   - **JSON-LD structured data & GEO**: Truthful Schema.org markup matching existing page content (`SoftwareApplication`, `WebSite`, `Organization`, `FAQPage`, `Article`, `Product`) + verifying key public content renders in initial HTML (SSR/SSG) with clear structure (explicit headings, direct answers).

**MANDATORY STOP GATE**: Wait for plan approval before modifying code.

---

## EXECUTION & FINAL VERIFICATION
1. Implement the approved improvements.
2. Verify in the integrated browser (or via Playwright / local browser) the rendered HTML of key pages (`<title>`, `<meta>`, valid syntax-error-free JSON-LD), as well as `/robots.txt`, `/sitemap.xml`, and a nonexistent URL (`404`).
3. Verify that build, typecheck, and linter pass.
4. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** containing: `Done / N/A` table, modified files, and remaining manual production actions (e.g., replacing placeholder `og:image` with the final asset, submitting the sitemap in Google Search Console).
