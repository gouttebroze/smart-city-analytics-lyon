# Documentation — Smart City Analytics

Documentation technique et fonctionnelle du projet Smart City Analytics Lyon–Saint-Étienne.

## Table des matières

- [État du projet](status.md)
- [Architecture](architecture/overview.md)
- [Infrastructure locale](infrastructure/local-environment.md)
- [Ingestion Redpanda vers PostgreSQL](ingestion/kafka-postgres.md)
- [Exploitation et diagnostic](operations/runbook.md)
- [Validation et qualité](quality/validation.md)
- [Maintenance documentaire](maintenance.md)
- [Journal de suivi](#journal-de-suivi)

## Journal de suivi

- [Semaine 52 — 2026](journal/2026-W52.md)

## Organisation

| Dossier | Contenu |
|---|---|
| `architecture/` | Architecture technique et stratégie Git |
| `infrastructure/` | Environnement local et services |
| `ingestion/` | Flux de collecte et de persistance |
| `operations/` | Commandes de diagnostic et exploitation |
| `quality/` | Tests et validation des données |
| `journal/` | Historique hebdomadaire du projet |

## Conventions documentaires

- Distinguer les éléments confirmés, à vérifier et proposés.
- Dater les validations techniques.
- Privilégier les liens vers les documents spécialisés.
- Éviter la duplication d'informations.
- Ne jamais documenter de secrets ou de valeurs issues du fichier `.env`.