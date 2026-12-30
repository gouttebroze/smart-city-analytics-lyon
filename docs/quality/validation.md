# Validation et qualité des données

**Dernière mise à jour : 29 décembre 2026**

## Table des matières

- [1. Niveaux de validation](#1-niveaux-de-validation)
- [2. État actuel](#2-état-actuel)
- [3. Tests réalisés](#3-tests-réalisés)
- [4. Tests à planifier](#4-tests-à-planifier)
- [5. Critères de validation pour les prochaines sources](#5-critères-de-validation-pour-les-prochaines-sources)

## 1. Niveaux de validation

La validation du pipeline repose sur six niveaux complémentaires :

1. **Infrastructure** : services démarrés et contrôles de santé positifs.
2. **Connectivité** : communication entre Python, Redpanda et PostgreSQL.
3. **Ingestion** : message publié, consommé et persisté.
4. **Intégrité** : vérification des champs, types, coordonnées, horodatages et contraintes.
5. **Résilience** : reprise, erreurs, doublons, commits et indisponibilité temporaire.
6. **Données réelles** : validation des sources, licences, fréquence et qualité métier.

## 2. État actuel

### Éléments confirmés

- PostgreSQL 16 et PostGIS 3.5 accessibles.
- Schémas `raw`, `staging` et `analytics` présents.
- Table `raw.traffic_events` opérationnelle.
- 8 événements enregistrés en base au 29 décembre 2026.
- Contrainte unique sur le triplet topic / partition / offset.
- Cluster Redpanda opérationnel après redémarrage.
- Topic `traffic.raw` disponible.
- Consumer Python fonctionnel sur les messages de test.
- Insertion des coordonnées géographiques vérifiée.

### Éléments non encore démontrés

- Ingestion continue de données urbaines réelles.
- Reprise automatique après panne.
- Gestion complète des messages invalides.
- Tests automatisés du consumer.
- Qualité métier des futures sources GTFS, GTFS-RT, GBFS, trafic et environnement.

## 3. Tests réalisés

Tests effectués le 24 décembre 2026.

| Test | Résultat | Observation |
|---|---|---|
| Connexion PostgreSQL | Validé | PostgreSQL 16.9 |
| Connexion PostGIS | Validé | PostGIS 3.5.2 |
| Redémarrage Redpanda | Validé | Cluster opérationnel |
| Publication / consommation | Validé | Message manuel, offset 5 |
| Insertion PostgreSQL | Validé | Événement enregistré |
| Géolocalisation | Validé | Coordonnées enregistrées dans PostGIS, offset 6 |
| Nouvelle insertion | Validé | Événement de validation, offset 7 |
| Gestion des doublons | Validé | Retour `rowcount = 0` |
| Commit Kafka | Validé | Offset suivant : 8 |
| Consumer group | Validé | Lag égal à 0 après les tests |

### Résultat global

La chaîne technique suivante a été validée sur des messages de test :

```text
Redpanda
    ↓
Consumer Python
    ↓
Décodage et extraction JSON
    ↓
PostgreSQL / PostGIS
    ↓
Commit Kafka
```

Ces résultats valident le fonctionnement nominal testé, mais ne constituent pas encore une validation complète de la résilience du pipeline.

## 4. Tests à planifier

### Tests unitaires

- Tester `parse_timestamp()`.
- Tester `extract_coordinates()`.
- Vérifier les coordonnées hors limites.
- Tester les champs absents ou de types incorrects.
- Tester les payloads JSON valides et invalides.

### Tests d'intégration

- Vérifier une insertion complète depuis Redpanda.
- Vérifier la gestion d'un doublon Kafka.
- Vérifier le commit après insertion réussie.
- Vérifier l'absence de commit en cas d'échec PostgreSQL.
- Tester la reprise du consumer après redémarrage.

### Tests de résilience

- Simuler une indisponibilité temporaire de PostgreSQL.
- Tester un arrêt entre insertion DB et commit Kafka.
- Définir une stratégie de gestion des messages invalides.
- Étudier une éventuelle Dead Letter Queue (DLQ).

Les tests devront être réalisés sans supprimer ni modifier les données historiques du projet.

## 5. Critères de validation pour les prochaines sources

Avant d'intégrer une nouvelle source de données, vérifier :

| Critère | Vérification attendue |
|---|---|
| Licence | Conditions de réutilisation compatibles |
| Disponibilité | Source accessible et documentée |
| Fréquence | Fréquence de mise à jour connue |
| Structure | Format et schéma identifiés |
| Complétude | Champs obligatoires disponibles |
| Qualité | Valeurs manquantes et incohérences contrôlées |
| Géographie | Coordonnées et référentiel géographique cohérents |
| Traçabilité | Source et date de collecte conservées |

Ces critères serviront de base à la validation des futurs flux STAS, TCL et autres sources de mobilité et d'environnement.
