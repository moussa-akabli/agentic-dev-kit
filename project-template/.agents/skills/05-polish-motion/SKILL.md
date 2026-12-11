---
name: 05-polish-motion
description: Audits and adds restrained, accessible, GPU-accelerated micro-interactions and motion polish (skeleton-to-content, input feedback, empty states, tactile feedback, interruptible transitions, prefers-reduced-motion). Use after static UI polish is finalized. Do not use for static layout, color, or typography redesigns.
---

# Mission : Audit & Implémentation de Micro-interactions Sobres (Motion Design)

Tu dois améliorer la sensation de fluidité et la qualité perçue de cette application en ajoutant des micro-interactions soignées et utiles, **sans jamais surcharger l'interface, modifier le design statique ni ralentir l'utilisateur**.

## Principes directeurs et Garde-fous
- **Utilité avant décoration** : une animation doit clarifier un changement d'état, une transition de chargement ou confirmer une action. **Ne cherche jamais à implémenter tout le catalogue** : sélectionne uniquement **4 à 7 interactions** réellement pertinentes selon la nature de l'application (sobre et rapide pour un outil métier ; légèrement plus expressif sur une landing page).
- **Règle N/A stricte** : n'invente aucune fonctionnalité (bascule de thème, sélection multiple, stepper, éditeur de texte) juste pour y coller une animation.
- **Interruptibilité & Vitesse** : toutes les animations doivent être immédiatement interruptibles (repartir de l'état courant si l'utilisateur change d'avis) et rapides : micro-interactions `120–200ms`, transitions d'interface `200–300ms`, sorties légèrement plus rapides que les entrées.
- **Accessibilité obligatoire** : respecte impérativement `@media (prefers-reduced-motion: reduce)` pour couper ou remplacer les mouvements par de simples fondus. Toute interaction par geste ou maintien long doit conserver une alternative clavier/clic standard (WCAG 2.2).
- **Mobile vs Desktop** : limite tout effet lié au curseur à `@media (hover: hover) and (pointer: fine)`. Ne lutte jamais contre le scroll natif du navigateur.
- **Performance & Dépendances** : anime uniquement des propriétés composites GPU (`transform`, `opacity`, `clip-path`), zéro saut de mise en page (CLS), cible 60 fps. Privilégie le **CSS natif** (ou View Transitions API) ou la librairie déjà installée. N'installe aucune nouvelle dépendance sans mon accord dans le plan.
- **Sécurité Git** : ne modifie aucune logique métier et ne fais aucun commit/push sans feu vert.

---

## ÉTAPE 0 — AUDIT & SÉLECTION (NE MODIFIE AUCUN FICHIER)

Inspecte la codebase et produis un **Implementation Plan (Artifact)** contenant :
1. **Profil de l'app & Stack animation** : type d'app (dashboard/productivité, e-commerce, landing, etc.), librairies déjà présentes (`motion` / `framer-motion`, `gsap`, `tailwindcss-animate`, View Transitions, CSS pur...).
2. **Sélection raisonnée** : parmi le catalogue ci-dessous, indique pour chaque item pertinent :
   - **Verdict** : `Retenu (Phase 1 — Socle)` / `Retenu (Phase 2 — Contextuel)` / `Rejeté (Surcharge ou N/A)` avec justification en 1 ligne
   - **Composants & fichiers précis ciblés**
   - **Approche technique, durées et courbes (easings/ressorts)**

**POINT D'ARRÊT OBLIGATOIRE** : attends ma validation du plan avant de modifier le code.

---

## CATALOGUE D'INSPIRATION (À FILTRER STRICTEMENT SELON L'APP)

### Socle prioritaire (fort impact UX, faible surcharge)
1. **Button press tactile** : léger retrait au clic (`scale(0.97–0.98)`) avec retour fluide à `1.00` sur les boutons d'action.
2. **Skeleton-to-content transition** : les placeholders fondent doucement vers le contenu réel **à emprise identique** (*same bounds, zero layout shift* — aucune variation de hauteur à l'arrivée des données).
3. **Real-time input feedback** : dans les formulaires critiques (ex. création de mot de passe), validation visuelle progressive en direct pendant la frappe sans jamais bloquer l'utilisateur.
4. **Animated empty-state transition** : lorsque le dernier élément d'une liste disparaît, l'état vide prend naturellement sa place (`~200ms` sortie, `~220ms` entrée) sans flash blanc brutal.
5. **Sliding tab indicator** : indicateur d'onglet ou de contrôle segmenté qui glisse (position + largeur animées ensemble).
6. **Icon morphing** : transition fluide entre deux états d'icône (menu/croix, chevron, play/pause, copier/validé, plus/moins) au lieu d'un remplacement instantané.
7. **Entrées/sorties de surfaces** : apparitions/disparitions douces (`4–8px` + `scale(0.98)` + `opacity`) sur les modales, popovers, dropdowns et toasts existants.

### Contextuelles (uniquement si le composant/flux existe déjà)
8. **Animated theme switching** : si bascule clair/sombre existante, révélation du nouveau thème depuis le centre du bouton cliqué (ex. View Transitions API avec fallback propre).
9. **Connected progress indicators** : dans un onboarding/stepper, liaison continue entre l'étape achevée et la suivante.
10. **Number counter** : comptage fluide et rapide (`<= 500ms`) sur les KPIs clés, obligatoirement avec `font-variant-numeric: tabular-nums`.
11. **Expanding cards** : carte qui s'ouvre depuis sa position initiale sans perdre le contexte de la liste.
12. **Expanding icon button** : bouton compact qui s'élargit au survol **et au `:focus-visible` clavier** pour révéler son libellé, sans provoquer de décalage du layout voisin.
13. **Directional slide** : dans un stepper/carrousel, entrée par la droite en avançant et par la gauche en reculant.
14. **Animated sorting / filtering** : transition de position (FLIP) lorsque l'ordre d'une liste courte change.
15. **Smooth drag & drop / Multi-selection stacking** : les autres éléments s'écartent fluidement pendant le glisser ; en multi-sélection, regroupement en pile unique avec badge de compteur.
16. **Animated undo** : suppression fluide avec retour à la position d'origine lors du clic sur « Annuler ».
17. **Swipe-to-action (mobile/listes)** : l'action se révèle progressivement pendant le glissement puis s'accroche (*drag, reveal, snap*), annulable en revenant en arrière, avec bouton alternatif accessible.
18. **Hold-to-confirm (actions destructrices critiques)** : maintien `~1,2s` avec remplissage de progression (relâcher trop tôt annule), **toujours doublé d'une alternative accessible au clavier / sans maintien**.
19. **Selection-aware floating toolbar** : sur un éditeur de texte riche existant, barre d'outils ancrée aux limites de la sélection sans la masquer.

### Bonus rares (à utiliser avec extrême parcimonie — plutôt landing pages / jalons majeurs)
20. **Magnetic CTA** : très léger déplacement vers le curseur (`<= 6–8px`), 1 CTA principal desktop max, à éviter dans les dashboards/formulaires.
21. **Mouse spotlight** : halo radial très subtil (`120px`, faible opacité) sur cartes sombres, desktop uniquement.
22. **Particle burst feedback** : courte célébration décorative (`~360ms`) réservée à un jalon majeur unique (ex. fin d'onboarding), jamais sur un clic courant, désactivée sous `prefers-reduced-motion`.

*(Note : ne pas implémenter d'« elastic overscroll » custom sur le web afin de ne pas casser le défilement natif du navigateur).*

---

## VÉRIFICATION FINALE (Walkthrough Artifact)
- Vérifie que le build, le lint et le typage passent.
- Teste les interactions clés sur **desktop et mobile** dans le navigateur intégré :
  - chargement lent (absence de saut sur skeleton → contenu) ;
  - annulation en cours de geste (relâcher tôt sur hold-to-confirm, retour arrière sur swipe) ;
  - navigation clavier (`Tab` / `:focus-visible`) ;
  - simulation de `prefers-reduced-motion: reduce` ;
  - clics rapides répétés (test d'interruptibilité) et absence de CLS.
- Résume dans un **Walkthrough Artifact** : animations implémentées, choix écartés (et pourquoi), durées/easings retenus, fichiers modifiés.