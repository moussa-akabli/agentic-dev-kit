---
name: 08-audit-cro
description: Audits public landing pages, pricing, signup friction, in-app empty states/onboarding, and privacy-friendly funnel analytics instrumentation without inventing fake social proof. Use to improve conversion and user activation. Do not use for technical SEO or static token styling.
---

# Mission : Audit Conversion (CRO), Onboarding & Instrumentation Analytics

Tu dois auditer le parcours d'acquisition et d'activation de cette application (landing page, pricing, inscription, premier écran après connexion) afin de réduire les frictions, clarifier la proposition de valeur et poser une couche d'analytics propre.

## Règles strictes & Garde-fous
- **Intégrité absolue (Zéro invention / Zéro dark pattern)** : n'invente JAMAIS de faux témoignages, faux logos d'entreprises, faux chiffres d'utilisateurs ou fausses urgences. Si une section de preuve sociale ou une garantie manque, signale-le dans le plan avec un emplacement optionnel clairement marqué `[À COMPLÉTER PAR LE FONDATEUR]` sans publier de fausses données.
- **Respect du Design System** : réutilise strictement les tokens, typographies et composants déjà en place dans le projet.
- **Vie privée & Légal** : n'envoie jamais de données personnelles sensibles (email, mot de passe, tokens, PII) dans les événements analytics. Ne rédige pas de textes juridiques définitifs à ma place : signale simplement les pages/liens légaux manquants.
- **Règle N/A** : si le projet n'a pas de landing page, de pricing ou d'inscription publique, marque ces axes `N/A`.
- **Sécurité Git** : aucun commit ni push sans mon feu vert.

---

## ÉTAPE 0 — AUDIT CRO, ONBOARDING & ANALYTICS (NE MODIFIE AUCUN FICHIER)

Inspecte les pages publiques, le flux d'inscription, le pricing et le premier écran utilisateur connecté, puis produis un **Implementation Plan (Artifact)** structuré en 5 axes :
1. **Clarté "5 secondes" (Landing / Hero)** : le visiteur comprend-il immédiatement ce que fait le produit, pour qui, et quelle action faire ? Repère le jargon technique, les titres flous, les CTA concurrents ou vagues (*"Submit"*, *"En savoir plus"*) et propose des reformulations concrètes orientées bénéfice.
2. **Réduction des frictions (Signup, Formulaires & Pricing)** : repère les champs inutiles à l'inscription, les ambiguïtés tarifaires, les erreurs de formulaire peu aidantes et le manque d'éléments de réassurance factuels près des CTA.
3. **Activation & États vides (Onboarding In-App)** : audite ce que voit un nouvel utilisateur la première fois qu'il se connecte. Repère les *empty states* muets ou déroutants et propose des messages + 1 CTA clair guidant vers la première action à valeur ajoutée.
4. **Plan de tracking Analytics minimaliste** : propose une petite couche d'abstraction propre (ex. `lib/analytics.ts`) prête à se brancher sur un outil respectueux de la vie privée (PostHog / Plausible / Umami ou celui déjà présent dans le projet) avec **5 à 8 événements clés maximum** du funnel (ex. `cta_clicked`, `signup_completed`, `onboarding_completed`, `core_action_performed`, `upgrade_clicked`). N'installe aucun SDK sans mon accord.
5. **Signaux de confiance & Hygiène légale** : vérifie la présence des liens essentiels dans le footer (Contact, Politique de confidentialité, CGU/Mentions légales) et liste ce qui manque.

**POINT D'ARRÊT OBLIGATOIRE** : attends ma validation (notamment sur toute proposition de copywriting et le choix de l'outil analytics) avant de modifier le code.

---

## EXÉCUTION & VÉRIFICATION FINALE
1. Applique uniquement les changements validés.
2. Parcoure le funnel complet dans le navigateur intégré (Landing → Signup → Premier écran vide → Première action clé) en desktop et mobile, et vérifie que les événements analytics se déclenchent proprement (avec un mode log/debug propre si aucune clé API analytics n'est configurée en local).
3. Vérifie que build, lint et typecheck passent.
4. Produis un **Walkthrough Artifact** contenant : améliorations CRO & onboarding appliquées (Avant / Après), dictionnaire des événements analytics implémentés, fichiers modifiés, et liste des éléments marketing/légaux à compléter manuellement par le fondateur.


