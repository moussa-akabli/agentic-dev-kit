---
name: ship-pr
description: Prepares clean atomic Conventional Commits and a Pull Request description after running full pre-commit quality and security checks. Use when the user wants to commit, push, or open a PR.
---

# Skill : Préparation de Commit & Pull Request Propre

## Garde-fou Absolu
Ne lance JAMAIS `git commit`, `git push` ou la création d'une PR sans avoir affiché le récapitulatif ci-dessous et obtenu mon feu vert explicite.

## ÉTAPE 1 — VÉRIFICATION GIT & HYGIÈNE DU DIFF
1. Vérifie la branche active (`git branch --show-current`). Si nous sommes sur `main` ou `master`, propose un nom de branche dédié (`feat/...`, `fix/...`, `refactor/...`) avant toute chose.
2. Inspecte `git status` et `git diff` en entier pour détecter et signaler :
   - Tout fichier sensible ou parasite (`.env*`, clés, dumps, captures temporaires, logs).
   - Tout `console.log` de debug oublié, code commenté mort ou changement hors périmètre.

## ÉTAPE 2 — CONTRÔLES DE QUALITÉ
1. Exécute les commandes de vérification définies dans `AGENTS.md` (`lint`, `typecheck`, `test`, `build`).
2. Si `gitleaks` est disponible localement, lance un scan des changements (`gitleaks git --pre-commit --redact --staged --verbose` ou sur le working tree).
3. **Si un contrôle échoue**, arrête-toi immédiatement et propose de le corriger avant tout commit.

## ÉTAPE 3 — PROPOSITION DE COMMIT(S) & PR (ATTENDRE VALIDATION)
Présente-moi pour validation :
1. **Plan de staging & commits atomiques** (format Conventional Commits) :
   - Liste précise des fichiers à stager (jamais `git add .` aveugle).
   - Message(s) de commit proposé(s) (ex. `feat(auth): ajouter validation zod sur signup`).
2. **Brouillon de Pull Request** prêt à publier :
   - **Résumé** (quoi et pourquoi en 2–3 points)
   - **Changements clés** (fichiers/modules impactés)
   - **Comment tester / Preuves** (commandes lancées + captures avant/après si UI)
   - **Risques / Migrations / Variables d'env** (`Aucun` ou liste précise)

**POINT D'ARRÊT OBLIGATOIRE** : n'exécute les commandes Git/GitHub qu'après ma confirmation.