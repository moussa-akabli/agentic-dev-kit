---
trigger: glob
globs: "**/*.ts, **/*.tsx, **/*.js, **/*.jsx, **/*.py"
description: Code cleanliness, strict typing, error handling, and modularity conventions for source files.
---

# Conventions de Code & Maintenabilité

- **Typage strict** : évite `any`, les casts dangereux (`as any`) et les `@ts-ignore` non justifiés. Partage les types/schémas entre frontend et backend.
- **Taille & Lisibilité** : garde les fonctions courtes et les composants ciblés. Si un fichier dépasse ~350 lignes en mélangeant UI, state complexe et appels réseau, découpe-le proprement.
- **Règle des 3 occurrences** : n'extrais une abstraction partagée que lorsqu'un pattern métier identique apparaît réellement à plusieurs endroits.
- **Gestion d'erreurs explicite** : ne laisse jamais de bloc `catch` vide ou silencieux ; renvoie des erreurs propres sans exposer de stack traces ou de détails internes au client.
- **Hygiène** : ne laisse aucun `console.log` de debug, import inutilisé ni bloc de code mort commenté.