---
trigger: always_on
description: Core engineering discipline, anti-hallucination, and execution guardrails for all projects.
---

# Discipline d'Exécution de l'Agent

- **Lire avant d'écrire** : lis toujours les fichiers ciblés et leurs appelants avant de proposer ou d'appliquer un changement.
- **Planifier avant de coder** : sur toute tâche touchant plus de 2 fichiers, ambiguë ou risquée, produis d'abord un *Implementation Plan* et attends ma validation explicite.
- **Minimal Diff** : modifie strictement ce qui est nécessaire à la tâche en cours. Ne refactorise pas du code hors périmètre et ne désactive jamais un test ou un contrôle de type pour faire passer un build.
- **Preuve par l'exécution** : ne déclare jamais une tâche ou un correctif terminé sans avoir réellement exécuté les vérifications applicables (`lint`, `typecheck`, `test`, `build`, ou vérification dans le navigateur).
- **Anti-Over-Engineering (YAGNI)** : choisis toujours la solution la plus simple, native et idiomatique. Pas d'abstractions prématurées ni d'architectures distribuées disproportionnées.
- **Stop & Ask** : arrête-toi et demande mon accord avant toute migration BDD destructive (`DROP`, `TRUNCATE`, suppression de colonne), ajout de service payant ou changement d'architecture structurant.