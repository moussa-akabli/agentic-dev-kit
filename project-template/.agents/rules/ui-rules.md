---
trigger: glob
globs: "**/*.tsx, **/*.jsx, **/*.vue, **/*.svelte, **/*.html, **/*.css, **/*.scss"
description: Standing UI, typography, spacing, accessibility, and motion rules when creating or editing frontend components.
---

# Règles UI Permanentes (Frontend)

- **Tokens d'abord** : utilise exclusivement les design tokens / variables du thème existant. Pas de couleurs hexadécimales ou gris arbitraires codés en dur.
- **Grille & Rayons** : tous les espacements (`padding`, `margin`, `gap`) en multiples de `4px`. Pour les éléments arrondis imbriqués, applique le rayon concentrique : `rayon_intérieur = max(0, rayon_extérieur - padding)`.
- **Typographie** : ne change pas la famille de police. Titres serrés (`line-height: 1.1`, `letter-spacing: -0.02em` dès `32px+`, `text-wrap: balance`), corps `line-height: 1.5`, labels majuscules `letter-spacing: +0.08em`, paragraphes longs bornés à `60ch–75ch`, chiffres/tableaux en `tabular-nums`.
- **Contrastes & Hiérarchie** : utilise les niveaux sémantiques (`primary` / `secondary` / `muted`) respectant **WCAG AA** (`>= 4.5:1` texte normal, `>= 3:1` grands titres). Opacité `38%` réservée uniquement aux états désactivés.
- **Ergonomie & Accessibilité** : états `:hover`, `:active` et `:focus-visible` visibles sur tout élément interactif (jamais `outline: none` sans alternative), zones tactiles `>= 44×44px` et inputs `>= 16px` sur mobile.
- **Motion & Dégradés** : animations courtes (`120–300ms`), GPU-only (`transform`, `opacity`), interruptibles, respectant `@media (prefers-reduced-motion: reduce)`. Effets souris uniquement sous `@media (hover: hover) and (pointer: fine)`. Utilise `in oklch` sur les dégradés CSS.