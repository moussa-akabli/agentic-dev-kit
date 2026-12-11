---
name: new-feature
description: Plans, specifies, implements, and tests a new product feature safely. Use when the user asks to add a new feature, screen, API endpoint, or user flow. Do not use for bug fixes or pure refactoring.
---

# Skill : Développement Propre d'une Nouvelle Fonctionnalité

## Objectif
Éviter le "vibe coding aveugle" en cadrant clairement le besoin, les cas limites et la sécurité avant d'écrire la moindre ligne de code.

## ÉTAPE 0 — MINI-SPEC & PLAN (NE MODIFIE AUCUN FICHIER)
1. Lis `AGENTS.md`, `docs/DECISIONS.md` (s'il existe) et les fichiers existants liés à la zone concernée.
2. Produis un **Implementation Plan (Artifact)** concis contenant :
   - **Objectif & Comportement attendu** (parcours utilisateur en 3–5 points).
   - **Cas limites (Edge Cases)** : états vides, chargement, erreurs réseau/serveur, accès non autorisé, doublons.
   - **Impact Données / API / Sécurité** : schéma/migration éventuelle, validation serveur des inputs, contrôle d'accès (auth + propriété/rôle).
   - **Fichiers à créer / modifier** (réutilisation maximale des composants UI et tokens existants).
   - **Plan de test** : quel(s) test(s) prouveront que la feature fonctionne.

**POINT D'ARRÊT OBLIGATOIRE** : attends ma validation du plan avant de coder.

## ÉTAPE 1 — IMPLÉMENTATION INCRÉMENTALE
1. Implémente la couche données/validation/API d'abord, puis l'interface utilisateur en respectant strictement le design system existant (tokens, grille 4pt, états `:focus-visible`, responsive).
2. N'introduis aucune nouvelle dépendance non validée dans le plan.
3. Ajoute au moins un test ciblé sur la logique critique ou l'endpoint créé (si un runner de test est présent).

## ÉTAPE 2 — VÉRIFICATION & LIVRABLE
1. Exécute `lint`, `typecheck`, `test` et `build`.
2. Teste le parcours complet dans le navigateur intégré (desktop + mobile si UI) et vérifie l'absence d'erreurs console.
3. Produis un **Walkthrough Artifact** résumant : ce qui a été implémenté, fichiers créés/modifiés, preuves de test/captures, et éventuels points de suivi.