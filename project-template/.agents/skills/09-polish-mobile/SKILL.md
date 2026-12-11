---
name: 09-polish-mobile
description: Audits and refactors mobile app and mobile-first PWA ergonomics, thumb-zone layout, safe areas, keyboard avoidance, OS touch targets, native gestures, haptics, Dynamic Type accessibility, offline states, and 60/120fps list performance. Use for React Native, Expo, Flutter, iOS, Android, or mobile-first PWA projects. Do not use for desktop-only web apps or backend APIs.
---

# Mission : Audit & Refonte Ergonomie Mobile (Apps Natives & PWA Mobile-First)

Tu dois auditer cette application mobile (ou PWA mobile-first) pour aligner son ergonomie, son accessibilité, sa résilience réseau et sa fluidité sur les standards natifs iOS (HIG) et Android (Material 3).

## Périmètre et Garde-fous stricts
- **Ergonomie, UI mobile & performance rendu uniquement** : ne modifie ni la logique métier, ni les contrats API, ni les parcours fonctionnels attendus.
- **Règle N/A stricte** : adapte chaque point à la stack réelle (ex. pas d'API Haptics native sur une PWA pure, `env(safe-area-inset-*)` en CSS vs `SafeAreaView` en React Native / `SafeArea` en Flutter). Marque `N/A` avec justification en 1 ligne ce qui ne s'applique pas.
- **Dépendances** : n'installe aucune nouvelle librairie (ex. `FlashList`, `Reanimated`, `expo-haptics`) sans mon accord explicite dans le plan.
- **Sécurité Git** : travaille en local uniquement, aucun `git commit` ni `git push` sans feu vert.

---

## ÉTAPE 0 — AUDIT MOBILE & PLAN (NE MODIFIE AUCUN FICHIER)

Inspecte le projet et produis un **Implementation Plan (Artifact)** contenant :
1. **Cartographie mobile** : stack détectée (React Native / Expo, Flutter, SwiftUI, Kotlin, Capacitor ou PWA Web), navigation (tabs, stack, drawer, sheets), gestion actuelle des safe areas et du clavier.
2. **Repérage des défauts ergonomiques** : écrans où les actions clés sont hors zone du pouce, inputs masqués par le clavier, cibles tactiles trop petites, textes coupés en police agrandie, listes non virtualisées.
3. **Mapping règle par règle (1 à 10)** : `Applicable` / `N/A`, écrans et fichiers impactés, correctif proposé.

**POINT D'ARRÊT OBLIGATOIRE** : présente ce plan et attends ma validation avant de modifier le code.

---

## LES 10 RÈGLES MOBILES À APPLIQUER

### 1. Ergonomie du Pouce (Thumb Zone)
- Place la navigation principale (Bottom Tab Bar, max 5 onglets) et les actions primaires dans la moitié inférieure de l'écran.
- Privilégie les **Bottom Sheets** (fermables au glissement vers le bas) aux modales centrées dont la croix de fermeture est inaccessible d'une main.

### 2. Safe Areas & Découpes Matérielles
- Protège strictement tout contenu interactif contre les encoches, Dynamic Island, barres de statut et Home Indicator (`SafeAreaView` / `useSafeAreaInsets` / `SafeArea` / `env(safe-area-inset-*)`), en mode portrait comme paysage.

### 3. Gestion du Clavier Virtuel (Keyboard Avoidance)
- Aucun champ de saisie actif ni bouton de soumission principal ne doit être masqué par le clavier.
- Permets de fermer le clavier intuitivement (tap en dehors ou au scroll).
- Renseigne systématiquement le bon type de clavier et d'auto-complétion (`email`, `numeric`, `tel`, `url`, `search`, `one-time-code`).

### 4. Cibles Tactiles & Espacements OS
- Toute cible interactive doit offrir une zone tactile d'au moins **`44×44pt`** (iOS) / **`48×48dp`** (Android) — via `hitSlop` ou padding étendu si l'icône visuelle est plus petite.
- Maintiens un espace minimal de **`8pt`** entre deux cibles adjacentes pour éviter les appuis accidentels.
- En web mobile / PWA, maintiens les champs `<input>` / `<select>` / `<textarea>` à **`>= 16px`** (évite le zoom forcé iOS).

### 5. Clarté Visuelle, Grille 4pt & Mode Sombre
- Un seul objectif principal évident par écran mobile ; évite les tableaux denses multi-colonnes (convertir en cartes empilées lisibles).
- Respecte la grille 4pt, les rayons concentriques et les contrastes **WCAG AA** (y compris en mode sombre avec élévation par niveaux de surface).

### 6. Gestes Natifs & Conventions Plateforme
- Préserve le geste retour natif (swipe-back iOS / geste retour Android) et utilise les patterns familiers (*pull-to-refresh* sur les flux, *swipe-to-action* annulable avec bouton alternatif accessible).
- Ne lutte jamais contre la physique de défilement native de l'OS.

### 7. Retours Haptiques Dosés *(Apps natives uniquement — `N/A` sur Web pur)*
- Ajoute un feedback haptique discret et cohérent uniquement sur les moments clés : `light` (toggle/sélection), `medium` (validation importante), `success / warning / error` (résultat d'action critique). Jamais sur le scroll ou les taps triviaux.

### 8. Accessibilité Mobile & Dynamic Type
- Supporte l'agrandissement de police système (**Dynamic Type / Font Scaling** jusqu'à ~200 %) sans chevauchement ni texte tronqué : évite les hauteurs fixes rigides sur les boutons et cartes contenant du texte.
- Fournis des labels accessibles (`accessibilityLabel` / `aria-label`) sur tous les boutons d'icônes et respecte la préférence système *Reduce Motion*.

### 9. Résilience Réseau & États Mobiles
- Soigne les états `loading` (skeletons de même hauteur, zéro saut), `empty` (guidant vers la première action), `error` (avec bouton **Réessayer** clair) et un indicateur hors-ligne non bloquant si l'app dépend du réseau.
- Assure un retour tactile/visuel immédiat (`< 100ms`) sur chaque interaction.

### 10. Fluidité 60/120fps & Mémoire
- Toute liste dynamique longue doit être virtualisée (`FlashList`, `FlatList` optimisée, `ListView.builder` ou virtualisation web) — jamais de `ScrollView` + `.map()` sur des listes potentiellement longues.
- Déporte les animations interactives sur le UI thread / GPU et vérifie le redimensionnement et le cache des images.

---

## VÉRIFICATION FINALE (Walkthrough Artifact)
1. Exécute build, typecheck, linter et tests existants.
2. Vérifie les écrans critiques sur **petit écran** (`375px` / iPhone SE) et **grand écran mobile** (simulateur / émulateur / viewport mobile du navigateur intégré), avec clavier ouvert, mode sombre et police agrandie.
3. Produis un **Walkthrough Artifact** résumant : tableau des 10 règles (`Fait` / `Partiel` / `N/A`), fichiers modifiés, et points restant à tester sur appareil physique (ex. haptics, encoche réelle).