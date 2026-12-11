---
name: 07-audit-seo
description: Audits and implements technical SEO, social sharing metadata (OpenGraph/Twitter), semantic HTML, robots.txt, sitemap.xml, and truthful JSON-LD structured data for Google and AI search (GEO) on public pages while keeping private routes noindex. Do not use for marketing copywriting.
---

# Mission : Audit & Implémentation SEO Technique, Partage Social et GEO (AI Search)

Tu dois rendre les pages publiques de cette application parfaitement indexables, partageables sur les réseaux sociaux et compréhensibles par les moteurs de recherche classiques (Google) ainsi que par les moteurs de réponse IA (GEO).

## Règles strictes & Garde-fous
- **Séparation Public vs Privé (Règle N/A)** : applique les optimisations d'indexation UNIQUEMENT aux pages publiques. Les espaces privés (`/dashboard`, `/app`, `/admin`, `/settings`, `/api`, pages authentifiées) doivent être explicitement exclus de l'indexation (`noindex` / `robots.txt`). Si l'application est 100 % privée derrière login, marque les sections publiques `N/A` et ne configure que le socle technique (titre, favicon, `robots.txt`, pages d'erreur).
- **Zéro spam & Zéro fausse donnée** : n'invente jamais de faux avis clients (`AggregateRating`), de fausses notes, de bourrage de mots-clés ni de pages artificielles. Les données structurées doivent refléter uniquement le contenu réel présent sur la page.
- **Ne change pas la logique métier ni le design visuel**.
- **Sécurité Git** : aucun commit ni push sans mon feu vert.

---

## ÉTAPE 0 — AUDIT SEO/GEO & PLAN (NE MODIFIE AUCUN FICHIER)

Inspecte les routes, layouts, métadonnées et contenus publics, puis produis un **Implementation Plan (Artifact)** couvrant :
1. **Cartographie des routes** : liste claire des routes `Publiques (à indexer)` vs `Privées (à bloquer)`.
2. **Audit point par point** (état actuel → cible ou `N/A`) :
   - **Métadonnées uniques** : `<html lang="...">`, `<title>` unique et descriptif par page (50–60 car.), `<meta name="description">` unique (140–160 car.), URLs `canonical` propres (avec URL de base issue d'une variable d'environnement).
   - **Partage social (OpenGraph & Twitter Cards)** : `og:title`, `og:description`, `og:type`, `og:url`, `og:image` (format 1200×630), `twitter:card` (`summary_large_image`), ainsi que le jeu de favicons (`icon`, `apple-touch-icon`, `manifest.webmanifest`).
   - **Crawlabilité & Statuts HTTP** : `robots.txt` propre, `sitemap.xml` généré dynamiquement ou au build (incluant uniquement les routes publiques valides), vraies pages `404` et `500` avec les bons codes HTTP.
   - **HTML sémantique & Liens** : un seul `<h1>` par page, hiérarchie logique `h1 → h2 → h3`, balises structurantes (`<header>`, `<nav>`, `<main>`, `<footer>`, `<article>`), attributs `alt` descriptifs sur les images informatives (`alt=""` sur les décoratives), vraies balises `<a href>` pour la navigation crawlable.
   - **Données structurées JSON-LD & GEO** : ajout de schémas Schema.org strictement véridiques et adaptés au contenu existant (`SoftwareApplication`, `WebSite`, `Organization`, `FAQPage`, `Article`, `Product`) + vérification que le contenu clé public est bien rendu dans le HTML initial (SSR/SSG) et structuré clairement (titres explicites, réponses directes).

**POINT D'ARRÊT OBLIGATOIRE** : attends ma validation du plan avant de modifier le code.

---

## EXÉCUTION & VÉRIFICATION FINALE
1. Implémente les améliorations validées.
2. Vérifie dans le navigateur intégré le HTML rendu des pages clés (`<title>`, `<meta>`, JSON-LD valide sans erreur de syntaxe), ainsi que les routes `/robots.txt`, `/sitemap.xml` et une URL inexistante (`404`).
3. Vérifie que le build, le typecheck et le linter passent.
4. Produis un **Walkthrough Artifact** contenant : tableau `Fait / N/A`, fichiers modifiés, et les actions manuelles restantes pour la prod (ex. remplacer l'image `og:image` finale si placeholder, soumettre le sitemap dans Google Search Console).
