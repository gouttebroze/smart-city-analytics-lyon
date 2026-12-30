# Ingestion Redpanda vers PostgreSQL

**Dernière mise à jour : 29 décembre 2026**

## Table des matières

- [1. Architecture du flux](#1-architecture-du-flux)
- [2. Topic Redpanda](#2-topic-redpanda)
- [3. Consumer Python](#3-consumer-python)
- [4. Persistance et idempotence](#4-persistance-et-idempotence)
- [5. Reprise et validations techniques](#5-reprise-et-validations-techniques)
- [6. État actuel](#6-état-actuel)
- [7. Limites et améliorations](#7-limites-et-améliorations)

## 1. Architecture du flux

Le pipeline actuel assure le transfert d'événements JSON depuis Redpanda vers PostgreSQL/PostGIS.

```mermaid
flowchart TD
    A["Message JSON"] --> B["Redpanda"]
    B --> C["Topic traffic.raw"]
    C --> D["Consumer Python"]
    D --> E["Décodage JSON"]
    E --> F["Extraction des données"]
    F --> G["Insertion PostgreSQL"]
    G --> H["Commit Kafka"]
    H --> I["raw.traffic_events"]
```

Le consumer traite les messages un par un et valide leur offset Kafka après la réussite de l'insertion en base.

## 2. Topic Redpanda

Configuration observée :

| Paramètre | Valeur |
|---|---|
| Nom | `traffic.raw` |
| Partition | `0` |
| Nombre de partitions | 1 |
| Nombre de réplicas | 1 |
| Broker interne | `redpanda:9092` |
| Accès depuis l'hôte | `localhost:19092` |

### Rétention

Paramètres précédemment observés :

- `retention.ms=604800000` : 7 jours.
- `retention.local.target.ms=86400000` : cible locale de 24 heures.

La cible locale ne doit pas être assimilée à une durée d'archivage garantie.

**Redpanda n'est pas utilisé comme archive longue durée.** PostgreSQL conserve les événements insérés indépendamment de la rétention du topic.

## 3. Consumer Python

Fichier : `src/smart_city/streaming/consumer_to_postgres.py`.

### Configuration

| Paramètre | Valeur |
|---|---|
| `bootstrap.servers` | `localhost:19092` |
| `group.id` | `smartcity-postgres-writer` |
| `auto.offset.reset` | `earliest` |
| `enable.auto.commit` | `False` |
| Topic souscrit | `traffic.raw` |

### Ordre de traitement

1. Lecture du message avec `poll()`.
2. Vérification des erreurs Kafka.
3. Décodage du contenu JSON.
4. Extraction des informations et coordonnées.
5. Insertion dans PostgreSQL.
6. Validation de la transaction à la sortie du contexte `psycopg`.
7. Commit Kafka synchrone avec `consumer.commit()`.

Le commit Kafka intervient donc après la transaction PostgreSQL.

### Données traitées

Le consumer exploite notamment :

- `event_type` : type d'événement.
- `source` : origine de l'événement.
- `event_timestamp` : date de l'événement.
- `latitude` et `longitude` : coordonnées géographiques.
- Le message JSON complet : conservé dans `payload`.

Les champs `event_type` et `source` disposent d'une valeur par défaut lorsque leur valeur est absente.

Les coordonnées sont utilisées pour créer un point géographique PostGIS lorsque leur extraction et leur validation réussissent.

## 4. Persistance et idempotence

Les événements sont enregistrés dans :

`raw.traffic_events`

La table contient notamment :

- l'identifiant de l'événement en base ;
- le topic, la partition et l'offset Kafka ;
- le type d'événement et sa source ;
- la date de collecte et la date de l'événement ;
- le payload JSON ;
- la géométrie PostGIS.

### Prévention des doublons

Une contrainte unique porte sur :

```sql
(kafka_topic, kafka_partition, kafka_offset)
```

L'insertion utilise :

```sql
ON CONFLICT (kafka_topic, kafka_partition, kafka_offset)
DO NOTHING;
```

Le consumer utilise `cur.rowcount` pour distinguer :

- `1` : événement inséré ;
- `0` : doublon ignoré.

Cette protection concerne un même message Kafka identifié par son topic, sa partition et son offset. Republier un contenu JSON identique crée normalement un nouvel offset : ce n'est donc pas le même message au sens de cette contrainte.

### Stratégie de traitement

La séquence insertion PostgreSQL puis commit Kafka est cohérente avec une approche *at-least-once* :

- si l'insertion réussit et que le commit Kafka échoue, le message peut être rejoué ;
- PostgreSQL ignore alors la réinsertion du même message grâce à la contrainte unique.

Cela ne constitue pas une garantie complète de traitement de bout en bout : les erreurs et les reprises doivent encore être renforcées.

## 5. Reprise et validations techniques

### Situation initiale — 24 décembre 2026

Avant la reprise :

- PostgreSQL contenait 5 événements.
- Les offsets 0 à 4 étaient présents en base.
- Le topic affichait `LOG-START-OFFSET=5` et `HIGH-WATERMARK=5`.
- Le consumer group `smartcity-postgres-writer` était dans l'état `Dead`.
- Aucun membre ni offset de partition n'était alors affiché.

Ces observations ne permettaient pas de reconstituer la cause exacte de la disparition des anciens messages du topic.

### Tests après redémarrage

| Offset | Test | Résultat |
|---:|---|---|
| 5 | Événement manuel de reprise | Inséré |
| 6 | Événement géolocalisé | Inséré |
| 7 | Événement de validation | Inséré |

Le test géolocalisé a permis de vérifier l'enregistrement des coordonnées dans PostGIS.

### Test d'idempotence

Un appel direct à `insert_event()` avec un message simulé reprenant l'identité Kafka de l'offset 7 a retourné `0`.

Le doublon a donc été ignoré comme attendu.

### Commit des offsets

Après le traitement de l'offset 7, le consumer group affichait :

| Indicateur | Valeur |
|---|---:|
| État | `Empty` |
| Membres actifs | 0 |
| `current_offset` | 8 |
| `log_start_offset` | 5 |
| `log_end_offset` | 8 |
| Lag | 0 |

`current_offset=8` signifie que le prochain offset attendu est 8. L'offset 7 a donc été traité et validé par le consumer.

## 6. État actuel

Au 29 décembre 2026 :

- PostgreSQL contient **8 événements** dans `raw.traffic_events`.
- Redpanda est opérationnel.
- Le consumer Python a été testé avec succès.
- Les insertions et la gestion des doublons ont été vérifiées.
- Le lag du consumer group était nul après les tests.

La chaîne technique est validée sur des messages de test. L'intégration de producteurs alimentés par des sources urbaines réelles reste à développer.

## 7. Limites et améliorations

Les évolutions suivantes restent à prévoir :

- Définir une stratégie de gestion des messages JSON invalides.
- Gérer les erreurs de validation des événements et des coordonnées.
- Définir une stratégie de reprise en cas d'indisponibilité PostgreSQL.
- Étudier une file de messages invalides ou *Dead Letter Queue* (DLQ).
- Tester explicitement un arrêt entre l'insertion PostgreSQL et le commit Kafka.
- Définir une politique de supervision et de journalisation.
- Préparer l'intégration des producteurs GTFS, GTFS-RT et autres sources de mobilité.
