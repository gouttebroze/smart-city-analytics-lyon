# Infrastructure locale

## Table des matières

- [Environnement](#environnement)
- [Services Docker](#services-docker)
- [Vérifications non destructives](#vérifications-non-destructives)
- [Précautions](#précautions)

## Environnement

Environnement de développement communiqué : Windows 10, WSL2 Ubuntu et Docker Desktop. Dépôt WSL2 :

```text
/home/data404/SCA_reel_time_analyse/smart-city-analytics-lyon
```

## Services Docker

| Service | Conteneur | Port hôte | Rôle |
|---|---|---:|---|
| PostgreSQL/PostGIS | `smartcity_postgres` | 5433 | Persistance |
| Redpanda | `smartcity_redpanda` | 19092 | Broker Kafka-compatible |
| Redpanda Console | — | 19644 | Interface de consultation |

Le projet Compose est lancé avec le nom `smart_city_lyon`.

## Vérifications non destructives

```bash
docker compose -p smart_city_lyon ps
docker exec smartcity_postgres pg_isready -U smartcity -d smartcity
docker exec smartcity_redpanda rpk cluster health
docker exec smartcity_redpanda rpk topic list
```

## Précautions

- Ne jamais afficher le contenu de `.env`.
- Ne jamais exécuter `docker compose down -v`, `docker volume prune` ou supprimer les volumes dans le cadre d'un diagnostic.
- Vérifier le projet Compose et les volumes avant toute opération de recréation de conteneur.
- Un conteneur `healthy` ne prouve pas à lui seul que le pipeline de données est fonctionnel.
