---
name: 06-audit-perf
description: Measures and optimizes frontend web performance and Core Web Vitals (LCP, INP, CLS, JS bundle size, images, fonts, request waterfalls, and memory leaks) without altering UI or behavior. Use for client-side speed optimization. Do not use for database indexing or security audits.
---

# Mission : Audit & Optimisation Performance Frontend (Core Web Vitals)

Tu dois mesurer puis optimiser les performances côté client de cette application (LCP, INP, CLS, poids du bundle JS et fluidité réseau) sans altérer le design ni les fonctionnalités.

## Règles strictes & Garde-fous
- **Mesurer avant d'optimiser** : pas d'optimisations à l'aveugle ni de micro-optimisations prématurées (n'enveloppe pas tous les composants dans `React.memo`/`useMemo`/`useCallback` sans problème de rendu avéré).
- **Zéro régression visuelle ou fonctionnelle** : le rendu UI et les micro-interactions existantes doivent rester intacts.
- **Règle N/A** : si un point ne concerne pas le projet (ex. aucune image lourde, pas de longue liste), marque-le `N/A` en une ligne.
- **Sécurité Git** : aucun commit ni push sans mon feu vert.

---

## ÉTAPE 0 — MESURE BASELINE & PLAN D'OPTIMISATION (NE MODIFIE AUCUN FICHIER)

Inspecte la codebase (et exécute un build de production + inspection dans le navigateur intégré si possible) pour produire un **Implementation Plan (Artifact)** contenant :
1. **Baseline mesurée** : taille des chunks/bundles principaux, poids total transféré sur les écrans clés, requêtes lentes ou en cascade, erreurs console.
2. **Audit sur 5 axes** (avec fichiers précis et gain attendu) :
   - **Images & Médias (LCP / CLS)** : formats non optimisés (PNG/JPG lourds vs WebP/AVIF), dimensions manquantes (`width`/`height` ou `aspect-ratio` provoquant du CLS), absence de priorité (`priority` / `fetchpriority="high"`) sur l'image hero LCP, absence de `loading="lazy"` sous la ligne de flottaison.
   - **Bundle JS & Splitting** : dépendances lourdes importées globalement, composants lourds non chargés en différé (`dynamic import` / lazy loading : éditeurs, graphiques, PDF, modales complexes), frontières client inutiles (ex. `'use client'` trop haut dans l'arbre en Next.js), imports empêchant le tree-shaking.
   - **Polices & Ressources critiques** : chargement bloquant des fonts, `font-display: swap`, graisses chargées inutilement, scripts tiers bloquants.
   - **Réseau & Data Fetching** : cascades de requêtes séquentielles remplaçables par `Promise.all` ou préchargement, données sur-récupérées (over-fetching), absence de debounce sur les champs de recherche/filtres.
   - **Runtime & Mémoire (INP)** : re-renders coûteux identifiés, fuites mémoire (`useEffect`, `EventListener`, `setInterval`, `ResizeObserver` sans cleanup), longues listes (> 200 items visibles) nécessitant pagination ou virtualisation.

**POINT D'ARRÊT OBLIGATOIRE** : présente ce plan priorisé par impact et attends ma validation avant d'éditer le code.

---

## EXÉCUTION & VÉRIFICATION FINALE
1. Applique les optimisations validées.
2. Relance le build de production, le typecheck, le linter et vérifie les écrans principaux dans le navigateur intégré.
3. Produis un **Walkthrough Artifact** comparant **Avant vs Après** (taille de bundle, nombre de requêtes, poids des assets, correctifs CLS/LCP/INP) et la liste des fichiers modifiés.
