---
name: 02-audit-security
description: Performs a pre-production security, data integrity, cost-protection, and backend reliability audit tailored for vibe-coded apps (IDOR, secrets, server validation, transactions, idempotency, rate limiting, DB indexing). Use before deploying to production. Do not use for visual UI changes.
---

# Mission : Audit Pré-Production (Sécurité, Fiabilité & Performance — Spécial Vibe Coding)

Tu dois auditer cette codebase avant sa mise en production pour détecter et corriger les failles de sécurité, bugs de données, fuites de coûts et goulots d'étranglement critiques.

## Règles strictes & Garde-fous
- **Anti-Over-Engineering (Règle YAGNI)** : adapte strictement tes recommandations à la taille et à la stack actuelle du projet. **N'ajoute aucune architecture hyperscale disproportionnée** (pas de microservices, Sharding, CQRS, Event Sourcing, Saga, Kafka, Service Discovery, ni de nouvelles briques d'infra lourdes). Privilégie des correctifs simples, idiomatiques et maintenables.
- **Ne casse aucune fonctionnalité** : préserve les comportements attendus par l'utilisateur.
- **Séparation Code vs Infra** : si un point relève de l'hébergeur / BDD managée (ex. backups automatiques, TLS, Reverse Proxy, WAF, Connection Pooler externe), ne le bricole pas en code — liste-le simplement dans une section « Actions côté Infra ».
- **Sécurité Git** : aucun `git commit`, `git push` ni déploiement sans mon feu vert.

---

## ÉTAPE 0 — AUDIT COMPLET ET PLAN PRIORISÉ (NE MODIFIE AUCUN FICHIER)

Inspecte l'ensemble du projet (frontend, backend/API, schéma BDD, middlewares, config, dépendances) et produis un **Implementation Plan (Artifact)** classant tous les problèmes repérés par sévérité :
- **P0 — Bloquant (Sécurité / Perte de données / Coûts non bornés)**
- **P1 — Important (Fiabilité / Performance réelle / Observabilité)**
- **P2 — Amélioration utile (Hygiène prod)**

Pour chaque problème détecté, indique :
1. **Catégorie & Sévérité** (`P0` / `P1` / `P2`)
2. **Fichier(s) et ligne(s) exacte(s)**
3. **Risque concret** (scénario d'exploit ou de panne en 1 phrase)
4. **Correctif simple proposé** (ou `Action côté Infra`)

**POINT D'ARRÊT OBLIGATOIRE** : attends ma validation du plan avant de modifier le code.

---

## CHECKLIST D'AUDIT À PASSER AU CRIBLE

### 1. Sécurité & Contrôle d'accès (Priorité P0)
- **Authentification & Autorisation (IDOR / BOLA)** : vérifie que chaque endpoint API / Server Action / requête BDD contrôle la session ET la propriété de la ressource (`userId` / rôle / règles RLS).
- **Secrets & Données sensibles** : recherche toute clé privée, token ou secret exposé côté client (`NEXT_PUBLIC_`, `VITE_`, bundle JS) ou codé en dur. Vérifie que les réponses API ne renvoient pas de champs sensibles (hash mot de passe, tokens, PII inutiles).
- **Validation côté serveur** : toutes les entrées utilisateur (`body`, `query`, `params`, uploads) doivent être validées et typées côté serveur (ex. Zod / Pydantic) — ne jamais faire confiance au frontend.
- **Failles classiques** : injections SQL/NoSQL, XSS (`dangerouslySetInnerHTML`, rendu HTML non sanitisé), SSRF, CORS trop permissif (`*` avec credentials), vérification des signatures sur les webhooks (ex. Stripe), limites de taille/type MIME sur les uploads.
- **Headers & Cookies** : cookies de session (`HttpOnly`, `Secure`, `SameSite`) et en-têtes de sécurité de base.

### 2. Intégrité des données & Fiabilité (Priorité P0/P1)
- **Transactions BDD** : vérifie que les opérations multi-étapes critiques (paiement, crédits, création liée sur plusieurs tables) utilisent des transactions atomiques.
- **Idempotency & Race Conditions** : identifie les actions vulnérables aux doubles clics, doubles requêtes ou webhooks rejoués (paiements, déductions de quotas/stocks, créations uniques) et sécurise-les (clés d'idempotence, contraintes d'unicité BDD, updates atomiques conditionnels).
- **Appels externes résilients** : ajoute des **timeouts** explicites sur les appels HTTP/API tiers et un **retry avec backoff exponentiel** uniquement sur les opérations sûres/idempotentes (sans bloquer indéfiniment l'utilisateur).
- **Gestion d'erreurs propre** : pas de crash silencieux, pas de stack traces ni d'erreurs SQL brutes renvoyées au client, présence d'Error Boundaries / pages d'erreur propres.

### 3. Performance, Coûts & Scalabilité pragmatique (Priorité P1)
- **Rate Limiting & Protection des coûts** : vérifie la présence d'un rate limiting sur les routes sensibles (login, signup, reset password, contact) et surtout sur tout endpoint coûteux (appels IA/LLM, envoi d'emails/SMS, génération de fichiers).
- **Base de données** : repère les requêtes **N+1**, les colonnes filtrées/jointes/triées sans **Database Indexing**, l'absence de **pagination / `LIMIT`** sur les listes, et vérifie la gestion du **Connection Pooling** (critique en environnement serverless).
- **Caching pragmatique** : ne propose du cache (HTTP headers ou cache léger) que sur des lectures lentes ou coûteuses clairement identifiées, avec une règle d'invalidation simple.

### 4. Supply Chain, Lockfiles & CVE Actives (Priorité P0/P1)
- **Lockfile commité obligatoire** : vérifie qu'un lockfile à jour (`pnpm-lock.yaml`, `package-lock.json`, `uv.lock`, `poetry.lock`, `go.sum`, `Cargo.lock`) est bien versionné (sans lockfile, les scanners retournent de faux négatifs).
- **Scan déterministe des dépendances** : lance `osv-scanner -r ./` (ou à défaut `pnpm audit` / `pip-audit`) pour inspecter les dépendances directes et transitives contre les bases CVE officielles.
- **Advisories récents & Reachability** : complète par une vérification web ciblée sur les advisories officiels récents (GHSA / NVD) des frameworks et briques critiques du repo (Next.js, React, Auth, ORM, FastAPI...), puis vérifie si la fonction vulnérable est réellement appelée (*reachability*) avant de proposer une mise à jour ciblée.
- **GitHub Actions & Extensions** : vérifie l'épinglage par commit SHA des workflows CI critiques et le suivi via `.github/dependabot.yml`.

### 5. Production Readiness & Observabilité (Priorité P1/P2)
- **Variables d'environnement** : validation fail-fast des variables requises au démarrage + fichier `.env.example` à jour.
- **Observabilité** : logs structurés propres sans fuite de secrets/PII, nettoyage des `console.log` de debug sensibles, endpoint `/health` si pertinent, et hook propre pour un suivi d'erreurs (type Sentry).
- **Backups / Disaster Recovery** : rappelle dans la section « Actions côté Infra » les vérifications à faire (sauvegardes automatiques BDD, limites de budget API/cloud).

---

## VÉRIFICATION FINALE (Walkthrough Artifact)
Après validation et application des correctifs :
1. Exécute le build, le typecheck, le linter et les tests existants (et ajoute/mets à jour des tests unitaires ou d'intégration sur les failles P0 critiques corrigées si un runner de test existe).
2. Produis un **Walkthrough Artifact** contenant :
   - Tableau des problèmes `P0 / P1 / P2` (`Corrigé` / `Différé` / `N/A`)
   - Liste des fichiers modifiés
   - Checklist courte des **Actions manuelles côté Infra** (backups BDD, limites de dépenses API, variables d'env en prod, DNS/TLS).

