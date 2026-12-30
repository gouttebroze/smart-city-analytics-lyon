# Runbook — exploitation locale

**Dernière mise à jour : 29 décembre 2026**

## Table des matières

- [1. Contrôle rapide](#1-contrôle-rapide)
- [2. Démarrage des services](#2-démarrage-des-services)
- [3. Redpanda](#3-redpanda)
- [4. PostgreSQL et PostGIS](#4-postgresql-et-postgis)
- [5. Consumer Python](#5-consumer-python)
- [6. Arrêt des services](#6-arrêt-des-services)
- [7. Commandes à éviter](#7-commandes-à-éviter)

## 1. Contrôle rapide

Depuis la racine du projet :

```bash
docker compose -p smart_city_lyon ps
```

Vérifier que PostgreSQL et Redpanda sont démarrés.

## 2. Démarrage des services

Démarrer les services définis dans Docker Compose :

```bash
docker compose -p smart_city_lyon up -d
```

Vérifier leur état :

```bash
docker compose -p smart_city_lyon ps
```

Si Redpanda est arrêté mais que le conteneur existe toujours :

```bash
docker start smartcity_redpanda
```

Contrôler ensuite la santé du cluster.

## 3. Redpanda

### Santé du cluster

```bash
docker exec smartcity_redpanda rpk cluster health
```

### Liste des topics

```bash
docker exec smartcity_redpanda rpk topic list
```

### Informations sur le topic

```bash
docker exec smartcity_redpanda rpk topic describe traffic.raw -p
docker exec smartcity_redpanda rpk topic describe traffic.raw -c
```

### État du consumer group

```bash
docker exec smartcity_redpanda \
  rpk group describe smartcity-postgres-writer --format json
```

Indicateurs importants :

- `state` : état du consumer group.
- `members` : nombre de consumers actifs.
- `current_offset` : prochain offset à traiter.
- `log_start_offset` : premier offset encore disponible.
- `log_end_offset` : limite de fin du journal.
- `lag` : nombre de messages restant à traiter.

Un groupe `Empty` avec zéro membre n'indique pas nécessairement une panne : le consumer peut simplement être arrêté.

### Consommation manuelle

Pour consulter les messages disponibles à partir du début de la rétention :

```bash
docker exec smartcity_redpanda \
  rpk topic consume traffic.raw \
  --offset start --num 1
```

Attention : une commande de consommation sans limite peut rester en attente si aucun message supplémentaire n'arrive. Vérifier les offsets et prévoir une limite de lecture.

## 4. PostgreSQL et PostGIS

### Vérifier le nombre d'événements

```bash
docker exec smartcity_postgres \
  psql -U smartcity -d smartcity \
  -c "SELECT COUNT(*) AS total_events FROM raw.traffic_events;"
```

### Vérifier les événements récents

```bash
docker exec smartcity_postgres \
  psql -U smartcity -d smartcity \
  -c "SELECT id, kafka_topic, kafka_partition, kafka_offset, event_type, source FROM raw.traffic_events ORDER BY id DESC LIMIT 10;"
```

### Vérifier les doublons Kafka

```bash
docker exec smartcity_postgres \
  psql -U smartcity -d smartcity \
  -c "SELECT kafka_topic, kafka_partition, kafka_offset, COUNT(*) FROM raw.traffic_events GROUP BY 1,2,3 HAVING COUNT(*) > 1;"
```

Une requête sans résultat confirme qu'aucun doublon n'est présent selon cette identité Kafka.

## 5. Consumer Python

### Préparation

Activer l'environnement virtuel depuis la racine du projet :

```bash
source .venv/bin/activate
```

Vérifier que le fichier `.env` est présent et que les variables de connexion nécessaires sont définies.

Ne jamais afficher ni copier les valeurs des secrets dans les journaux ou la documentation.

### Lancement

```bash
python -m smart_city.streaming.consumer_to_postgres
```

Le consumer écoute le topic `traffic.raw`.

### Arrêt

Utiliser `Ctrl+C` dans le terminal où le consumer est lancé.

Le programme ferme alors le consumer dans son bloc `finally`.

### Vérification après traitement

Contrôler :

1. Le message affiché par le consumer.
2. La présence de l'événement dans PostgreSQL.
3. La progression du consumer group.
4. Le lag après arrêt du consumer.

## 6. Arrêt des services

Pour arrêter les conteneurs sans supprimer les volumes :

```bash
docker compose -p smart_city_lyon stop
```

Cette commande conserve les conteneurs et les données persistantes.

Pour les redémarrer :

```bash
docker compose -p smart_city_lyon start
```

## 7. Commandes à éviter

Ne pas exécuter dans le cadre d'un diagnostic courant :

- `docker compose down -v`
- `docker volume prune`
- suppression ou recréation non planifiée du topic.
- suppression ou réinitialisation du consumer group.
- suppression manuelle des données PostgreSQL.

Ces opérations peuvent entraîner une perte de données ou rendre les validations précédentes impossibles à reproduire.

**Principe :** privilégier les commandes de diagnostic en lecture seule et vérifier les conséquences avant toute opération de maintenance.
