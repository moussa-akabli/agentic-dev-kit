---
name: 03-audit-tests
description: Designs and implements a pragmatic 80/20 test safety net covering the app's most critical user paths (auth, permissions, core CRUD, payments, E2E smoke tests). Use when adding regression tests. Do not use for fixing a single isolated bug (use debug-fix instead).
---

# Mission : Mise en Place d'un Filet de Sécurité (Tests des Parcours Critiques)

Tu dois identifier les parcours les plus critiques de cette application et mettre en place une suite de tests fiable et ciblée pour empêcher toute régression silencieuse lors des futures évolutions.

## Règles strictes & Garde-fous
- **Pragmatisme (Règle 80/20)** : ne cherche PAS 100 % de couverture de code. N'écris pas de tests fragiles sur les détails CSS ou des fonctions triviales. Concentre-toi uniquement sur ce qui ferait mal si ça cassait en production.
- **Tests honnêtes (Anti-Sur-Mocking)** : ne mocke jamais la logique que tu es en train de tester. Mocke uniquement les frontières externes (Stripe, API LLM, envoi d'emails/SMS).
- **Sécurité des données** : les tests ne doivent JAMAIS toucher une base de données de production, ni déclencher de vrais paiements ou envois d'emails.
- **Outillage existant d'abord** : utilise le framework de test déjà installé dans le projet (`vitest`, `jest`, `pytest`, `playwright`, etc.). Si aucun n'est installé, propose un choix léger dans le plan et attends mon accord avant installation.
- **Sécurité Git** : aucun commit ni push sans mon feu vert.

---

## ÉTAPE 0 — AUDIT DE RISQUES & PLAN DE TESTS (NE MODIFIE AUCUN FICHIER)

Inspecte la codebase et produis un **Implementation Plan (Artifact)** contenant :
1. **État actuel des tests** : outils présents, tests existants (et s'ils passent ou sont cassés).
2. **Cartographie des 5 à 10 parcours les plus critiques** (selon l'app : authentification, contrôle d'accès / protection anti-IDOR, flux métier principal CRUD, paiements/webhooks/quotas, calculs critiques).
3. **Stratégie légère proposée** :
   - **Tests unitaires** : uniquement sur la logique métier pure et critique (calculs, validations, permissions, parsers).
   - **Tests d'intégration** : sur les endpoints API / Server Actions clés (cas passant + entrées invalides `400` + accès non autorisé `401/403`).
   - **Tests E2E (Smoke / Happy Paths)** : 2 à 4 parcours utilisateurs complets dans le navigateur si un outil E2E est pertinent.

**POINT D'ARRÊT OBLIGATOIRE** : attends ma validation du plan avant d'installer quoi que ce soit ou d'écrire les tests.

---

## EXÉCUTION & VÉRIFICATION FINALE
1. Implémente les tests validés de manière déterministe (zéro test aléatoire / flaky, pas de `sleep` arbitraires).
2. Si un test révèle un vrai bug existant dans le code métier, **ne contourne pas le test** : corrige le bug ou signale-le moi clairement.
3. Exécute réellement toute la suite de tests (et vérifie que build + lint + typecheck passent).
4. Produis un **Walkthrough Artifact** contenant : liste des parcours couverts, résultats d'exécution réels, bugs éventuellement découverts, et la commande exacte à lancer avant chaque déploiement.
