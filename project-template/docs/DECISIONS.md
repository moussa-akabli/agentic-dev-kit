# Journal des Décisions Techniques (ADR)

Ce fichier recense les choix structurants du projet. **L'agent doit le lire avant tout changement d'architecture et ne jamais revenir sur une décision active sans accord explicite.**

---

## Format d'une entrée
- **Date** : AAAA-MM-JJ
- **Statut** : `Actif` | `Remplacé par ADR-XXX`
- **Contexte** : Pourquoi ce choix s'est posé.
- **Décision** : Ce qui a été retenu (et ce qui a été écarté).
- **Conséquences** : Règles pratiques à suivre dans le code.

---

## ADR-001 — Stack technique initiale *(exemple à remplacer)*
- **Date** : AAAA-MM-JJ
- **Statut** : `Modèle (à remplacer au démarrage du projet)`
- **Contexte** : Choisir une stack simple, typée et rapide à maintenir sans sur-ingénierie.
- **Décision** : [Ex. Next.js + Tailwind CSS + Drizzle ORM + Better Auth]. Écarté : microservices, Redux, auth maison.
- **Conséquences** : Toute nouvelle feature suit les conventions de `AGENTS.md` et utilise l'ORM défini (aucune requête SQL brute non paramétrée).