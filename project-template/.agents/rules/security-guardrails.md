---
trigger: always_on
description: Always-on security, secrets protection, server-side validation, and access control guardrails.
---

# Garde-fous Sécurité Permanents

- **Zéro fuite de secrets** : ne lis, n'affiche, ne logue et ne commite jamais `.env*`, clés API privées ou tokens. Ne mets jamais de secret dans une variable exposée côté client (`NEXT_PUBLIC_*`, `VITE_*`).
- **Validation côté serveur obligatoire** : toute entrée utilisateur (`body`, `query`, `params`, uploads) reçue par une route API ou Server Action doit être validée par schéma côté serveur (ex. Zod / Pydantic) — ne fais jamais confiance au frontend.
- **Contrôle d'accès anti-IDOR** : toute opération lisant ou modifiant une ressource privée doit vérifier à la fois l'authentification ET la propriété/rôle (`userId` / RLS).
- **Protection des données & coûts** :
  - Requêtes BDD paramétrées uniquement (anti-SQLi) et toujours paginées (`LIMIT`).
  - Vérifie la signature cryptographique de tout webhook entrant (ex. Stripe).
  - Ajoute un timeout explicite sur les appels HTTP externes et protège les endpoints coûteux (IA, emails, auth) par rate limiting.
- **Zéro auth/crypto maison** : utilise toujours la librairie d'auth et les primitives cryptographiques standards.