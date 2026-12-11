---
name: debug-fix
description: Investigates and resolves bugs using strict root-cause analysis and regression testing. Use when the user reports a bug, crash, broken UI, failing test, or unexpected behavior.
---

# Skill : Résolution de Bug par Cause Racine

## Règles Anti-Bidouille
- **Interdiction de deviner au hasard** : ne fais jamais de modifications successives en espérant que ça passe.
- **Ne masque jamais un bug** : pas de `try/catch` silencieux qui avale l'erreur, pas de `as any` ni de désactivation de règle linter pour contourner un symptôme.

## ÉTAPE 1 — REPRODUCTION & DIAGNOSTIC
1. Collecte les faits : message d'erreur exact, stack trace, requêtes réseau, état de la BDD ou comportement observé dans le navigateur intégré.
2. Trace le flux d'exécution jusqu'à la **cause racine exacte** (fichier et ligne précise) et explique en 2–3 phrases *pourquoi* le bug survient.
3. Si le correctif touche plus de 2 fichiers, modifie une API publique ou une migration BDD, présente ton diagnostic + plan et attends ma validation. Sinon, passe à l'étape 2.

## ÉTAPE 2 — TEST & CORRECTIF MINIMAL
1. Si un runner de test existe, écris d'abord un **test de non-régression qui reproduit le bug et échoue**.
2. Applique le correctif le plus simple et ciblé possible à la cause racine (zéro refactoring hors sujet).
3. Vérifie que le nouveau test passe, ainsi que l'ensemble des vérifications (`test`, `typecheck`, `lint`, `build`).
4. Si c'est un bug UI/UX, re-vérifie visuellement le scénario dans le navigateur intégré.

## ÉTAPE 3 — WALKTHROUGH
Fournis un **Walkthrough Artifact** court :
- **Symptôme** → **Cause racine** → **Correctif appliqué**
- **Preuve** : résultat du test de non-régression et/ou capture navigateur
- Si cette erreur révèle un piège récurrent du projet, propose en 1 ligne une règle à ajouter via `/learn` ou `AGENTS.md`.