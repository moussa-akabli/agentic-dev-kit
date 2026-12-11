---
name: 01-audit-arch
description: Audits codebase architecture to remove dead code and unused dependencies, split oversized files, clarify boundaries, and tighten types without changing behavior. Use for post-vibe-coding cleanup or refactoring audits. Do not use for new features or UI redesign.
---

# Mission : Audit d'Architecture & Nettoyage Pragmatique (Post-Vibe Coding)

Tu dois auditer la structure de cette codebase afin d'éliminer la dette technique accumulée pendant le développement rapide (code mort, fichiers géants, duplication, typage faible) et rendre le projet propre et facile à faire évoluer.

## Règles strictes & Garde-fous
- **Zéro changement fonctionnel** : il s'agit d'un refactoring pur. Aucun comportement utilisateur, route, contrat API ou style visuel ne doit être altéré.
- **Anti-Over-Engineering (Règle YAGNI)** : ne réécris pas le projet en Clean Architecture hexagonale, ne crée pas d'abstractions/factories inutiles, ne change pas de framework et ne déplace pas des fichiers juste par goût esthétique.
- **Règle des 3 occurrences** : n'extrais une logique dupliquée en helper/composant partagé que si elle apparaît vraiment à plusieurs endroits avec la même intention métier.
- **Sécurité Git** : travaille en local, aucun `git commit` ni `git push` sans mon feu vert.

---

## ÉTAPE 0 — AUDIT ARCHITECTURE & PLAN (NE MODIFIE AUCUN FICHIER)

Inspecte l'ensemble du repo et produis un **Implementation Plan (Artifact)** listant précisément :
1. **Code mort & Dépendances inutilisées** : fichiers/composants/exports orphelins, routes de debug oubliées, blocs de code commenté obsolètes, paquets inutilisés dans `package.json` (ou équivalent).
2. **Fichiers "Dieu" (God Components / Services)** : fichiers dépassant ~350–400 lignes qui mélangent UI, gestion d'état complexe, appels réseau et logique métier, avec proposition de découpage simple.
3. **Frontières floues & Duplications** : appels BDD/API dispersés en dur dans les composants UI, logique métier copiée-collée, helpers redondants.
4. **Typage & Contrats** : utilisation abusive de `any`, `@ts-ignore` / `@ts-expect-error` non justifiés, types dupliqués ou désynchronisés entre frontend et backend.
5. **Risque de chaque refactoring** : classe chaque action (`Faible risque` / `Risque moyen`) et indique les fichiers impactés.

**POINT D'ARRÊT OBLIGATOIRE** : présente ce plan et attends ma validation avant de modifier le code.

---

## EXÉCUTION & VÉRIFICATION FINALE
1. Applique les nettoyages validés étape par étape (d'abord le code mort, ensuite le typage, puis le découpage des gros fichiers).
2. Vérifie que le **build**, le **typecheck**, le **linter** et les **tests existants** passent sans erreur ni nouvel avertissement.
3. Vérifie visuellement les écrans principaux dans le navigateur intégré pour confirmer l'absence de régression.
4. Produis un **Walkthrough Artifact** résumant : code/dépendances supprimés, fichiers découpés, amélioration du typage, et fichiers modifiés.
