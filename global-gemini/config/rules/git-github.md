---
trigger: always_on
description: Git branching, Conventional Commits, Pull Request, and destructive command safety rules.
---

# Règles Git & GitHub

- **Protection de `main`** : ne travaille jamais directement sur `main` ou `master`. Crée toujours une branche dédiée (`feat/...`, `fix/...`, `refactor/...`, `chore/...`).
- **Commits atomiques (Conventional Commits)** : utilise strictement `<type>(<scope>): <résumé impératif>` (`feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `chore`, `ci`). 1 commit = 1 intention logique claire.
- **Staging contrôlé** : jamais de `git add .` ou `git add -A` aveugle. Vérifie toujours `git status` et `git diff --staged` pour exclure `.env*`, clés, logs et fichiers temporaires.
- **Actions strictement bloquées sans feu vert explicite** : `git commit`, `git push`, `git push --force`, `git reset --hard`, `git clean -fd`, suppression de branche distante, merge ou déploiement en production.
- **Pull Requests** : toute PR doit inclure Résumé, Changements clés, Preuves de test (et captures avant/après si UI), ainsi que les Risques / Migrations éventuels.