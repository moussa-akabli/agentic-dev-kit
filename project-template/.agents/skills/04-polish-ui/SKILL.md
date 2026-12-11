---
name: 04-polish-ui
description: Audits and refactors static UI design tokens, typography, contrast, 4pt spacing, concentric radii, and OKLCH gradients without changing logic. Use when polishing visual design.
---

# Mission : Audit UI et Refonte Visuelle Systématique

Tu dois auditer cette codebase puis appliquer un redesign visuel strict basé sur des règles canoniques de typographie, de fondamentaux UI et de dégradés OKLCH.

## Périmètre et Garde-fous stricts
- **Styles et tokens uniquement** : ne modifie ni les fonctionnalités, ni la logique métier, ni les textes/copywriting, ni le routage, ni la structure fonctionnelle des pages.
- **Ne change pas la famille de police** : améliore la typographie uniquement par la hiérarchie, les tailles, les graisses, l'interlignage, le tracking, l'opacité et les espacements.
- **Règle N/A (Anti-invention)** : avant d'appliquer une règle, vérifie que l'élément ou le pattern existe réellement dans l'application (ex. thème sombre, dégradés, cartes imbriquées). S'il n'existe pas, marque la règle `N/A` avec une justification en une ligne et ne l'implémente pas. N'invente aucun écran, composant ou effet décoratif pour satisfaire une règle.
- **Sécurité Git** : travaille uniquement en local dans le workspace. Ne fais aucun `git commit`, `git push` ni déploiement sans mon feu vert explicite.

---

## ÉTAPE 0 — AUDIT DE LA CODEBASE ET PLAN (NE MODIFIE AUCUN FICHIER)

Avant d'écrire ou modifier la moindre ligne de code, inspecte le projet et produis un **Implementation Plan (Artifact)** contenant :

1. **Cartographie technique** :
   - Stack détectée (framework, librairie UI, système de style : Tailwind / CSS Variables / CSS Modules / SCSS / etc., gestion des thèmes clair/sombre).
   - Emplacement exact des design tokens actuels (tailles de police, `line-height`, `letter-spacing`, couleurs de texte et surfaces, espacements, `border-radius`, ombres, dégradés).
2. **Repérage des défauts UI existants** :
   - Liste concrète des composants, écrans et fichiers qui présentent des incohérences visuelles par rapport aux 15 règles ci-dessous (ex. gris codés en dur, espacements hors grille 4pt, rayons imbriqués non concentriques, manque de hiérarchie typographique, dégradés RGB ternes, surcharge de couleurs d'accent).
3. **Mapping règle par règle (1 à 15)** :
   - Pour chaque règle, indique dans un tableau :
     - **Statut** : `Applicable` ou `N/A` (avec justification)
     - **Fichiers / Tokens / Composants ciblés**
     - **Valeur actuelle → Valeur cible**
     - **Points d'attention** (ex. impact sur le contraste WCAG AA ou sur les thèmes clair/sombre)

**POINT D'ARRÊT OBLIGATOIRE** : présente-moi cet *Implementation Plan* et attends ma validation explicite avant de toucher au code.

---

## RÈGLES DESIGN À APPLIQUER (VALEURS CANONIQUES)

Privilégie toujours la mise à jour centralisée des design tokens / variables globales avant d'ajuster les composants individuels. Applique les phases dans l'ordre suivant après ma validation :

### PHASE 1 — TYPOGRAPHIE (Prioritaire)
1. **Hiérarchie visuelle** : différencie clairement l'importance des textes par la taille et la graisse pour guider le regard. Un seul niveau typographique principal (point focal) par écran ou vue.
2. **Tracking (`letter-spacing`)** :
   - Titres `>= 32px` (2rem+) : `-0.02em`
   - Corps de texte : `0em` (naturel)
   - Petits labels / overlines / badges en majuscules (`uppercase`) : `+0.08em`
   *(Appliquer ces valeurs de façon strictement uniforme partout).*
3. **Interlignage (`line-height`)** :
   - Titres : `1.1` (plus le texte est grand, plus les lignes sont serrées)
   - Corps de texte UI : `1.5`
   - Textes longs / paragraphes de lecture : `1.6` accepté
4. **Opacité plutôt qu'une palette de gris éclatée** :
   - Remplace la multiplication de gris arbitraires par une seule couleur de texte de base (`foreground` : encre/noir en thème clair, blanc en thème sombre) modulée en opacité :
     - `100%` : texte principal / titres prioritaires
     - `87%` : texte courant important
     - `60%` : texte secondaire / métadonnées
     - `38%` : états désactivés uniquement — **jamais** pour du texte lisible (échoue au contraste WCAG AA).
5. **Contraste sémantique en niveaux** : structure les couleurs de texte en niveaux clairs (`primary` / `secondary` / `tertiary` ou `muted`) plutôt qu'une seule couleur uniforme.
6. **Proximité typographique** : rapproche les éléments liés (titre + sous-titre, label + valeur) et sépare les groupes distincts par l'espace blanc seul, en retirant les bordures ou séparateurs inutiles quand l'espacement suffit.

### PHASE 2 — FONDAMENTAUX UI & SYSTÈME SPATIAL
7. **Rayons concentriques (`border-radius`)** : pour tout élément arrondi imbriqué dans un conteneur arrondi, applique la formule :
   `rayon_intérieur = max(0, rayon_extérieur - padding)`
   *(Exemple : conteneur `24px` avec padding `16px` → élément interne `8px`).*
8. **Grille d'espacement 4 points** : aligne tous les `padding`, `margin` et `gap` sur des multiples de `4px` (`4, 8, 12, 16, 20, 24, 32, 40, 48...`). Corrige les valeurs arbitraires hors grille (ex. `10px`, `14px`, `18px`, `22px`).
9. **Profondeur en 3 couches** : sur les surfaces élevées (cartes, modales, popovers, boutons flottants pertinents), remplace les ombres plates génériques par une combinaison structurée :
   - Ombre ambiante douce et diffuse
   - Ombre de contact plus serrée
   - Léger liseré / bordure subtile pour détacher le contour
10. **Élévation des surfaces (en particulier en thème sombre)** : définis des niveaux explicites (`base` → `surface/primary` → `elevated` → `overlay`). En mode sombre, rends les surfaces plus proches progressivement plus claires afin de créer la hiérarchie sans multiplier les ombres lourdes.
11. **Équilibre des couleurs 60 : 30 : 10** : rationalise les rôles chromatiques avant toute retouche esthétique :
    - `60%` couleur dominante (fond / canvas)
    - `30%` couleur secondaire (cartes, panneaux, structure)
    - `10%` couleur d'accent (actions principales et points d'attention critiques uniquement)

12. **États interactifs & Focus** : uniformise `:hover`, `:active` et un anneau `:focus-visible` accessible sur tous les éléments interactifs (jamais `outline: none` sans alternative visible).
13. **Confort de lecture & Chiffres** : limite les paragraphes longs à `60ch–75ch`, applique `text-wrap: balance` aux titres et `font-variant-numeric: tabular-nums` aux tableaux, prix, compteurs et statistiques.
14. **Ergonomie tactile & Inputs** : assure des zones cliquables suffisantes (`>= 44×44px` sur mobile, même via zone étendue) et une taille de police `>= 16px` sur les champs de saisie mobile.

### PHASE 3 — DÉGRADÉS (Uniquement s'il en existe déjà)
15. **Interpolation OKLCH** : convertis les dégradés existants de RGB vers OKLCH afin d'éviter la désaturation grise au centre, **sans changer les couleurs de départ/arrivée** et **sans créer de nouveaux dégradés**.
    - CSS : `linear-gradient(to right, #A, #B)` → `linear-gradient(in oklch to right, #A, #B)` (idem pour `radial-gradient` / `conic-gradient` ou modificateur OKLCH de Tailwind v4 si applicable).
    - Si aucun dégradé n'existe dans le projet, marque cette règle `N/A`.

---

## EXÉCUTION ET VÉRIFICATION FINALE

1. **Avant toute modification du code** (dès que j'ai validé le plan) : si le serveur de dev peut être lancé, capture des screenshots **AVANT** des écrans principaux (en mode clair et sombre s'ils existent) via le navigateur intégré.
2. **Implémentation** : applique les Phases 1, 2 puis 3 proprement. Vérifie que le build, le linter et le typage passent sans régression.
3. **Contrôle qualité visuel & accessibilité** :
   - Capture des screenshots **APRÈS** sur exactement les mêmes écrans et états.
   - Vérifie le contraste **WCAG AA** (`>= 4.5:1` texte normal, `>= 3:1` grands titres) pour les niveaux `87%` et `60%` sur les fonds réels de l'app ; confirme qu'aucun texte lisible n'est à `38%`.
   - Vérifie qu'aucun rayon concentrique ne crée de débordement visuel, que les espacements respectent la grille 4pt et que les dégradés OKLCH conservent leurs teintes d'origine.
4. **Livrable final (Walkthrough Artifact)** :
   - Tableau final règle par règle (`Fait` / `Partiel` / `N/A` + raison)
   - Tableau des tokens `Avant → Après`
   - Liste complète des fichiers modifiés
   - Captures comparatives Avant / Après
   - Attends mes instructions avant tout commit.