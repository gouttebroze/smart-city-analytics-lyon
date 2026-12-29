# État du projet — Smart City Analytics

**Dernière mise à jour : 29 décembre 2026**

## Table des matières

- [1. Périmètre](#1-périmètre)
- [2. État technique](#2-état-technique)
- [3. Chaîne de données validée](#3-chaîne-de-données-validée)
- [4. Validations réalisées](#4-validations-réalisées)
- [5. Points restant à développer](#5-points-restant-à-développer)
- [6. Prochaine étape](#6-prochaine-étape)

## 1. Périmètre

Projet d'analyse de données urbaines et de mobilité durable sur le territoire Lyon – Saint-Étienne – Vallée du Gier.

## 2. État technique

| Composant | État |
|---|---|
| Environnement Python | Opérationnel |
| Docker Compose | Opérationnel |
| PostgreSQL 16 / PostGIS 3.5 | Opérationnel |
| Redpanda | Opérationnel |
| Topic `traffic.raw` | Créé et testé |
| Consumer Python | Fonctionnel |
| Insertion PostgreSQL | Validée |
| Géolocalisation PostGIS | Testée |

## 3. Chaîne de données validée

```text
Message JSON
    ↓
Redpanda — traffic.raw
    ↓
Consumer Python
    ↓
Validation et extraction des données
    ↓
PostgreSQL / PostGIS
    ↓
raw.traffic_events
```

## 4. Validations réalisées

Tests réalisés le 24 décembre 2026 :

- Connexion PostgreSQL et PostGIS vérifiée.
- Redémarrage et fonctionnement de Redpanda vérifiés.
- Insertion d'un événement manuel (offset 5).
- Insertion d'un événement géolocalisé (offset 6).
- Insertion d'un événement de validation (offset 7).
- Vérification de la gestion des doublons avec `ON CONFLICT DO NOTHING`.
- Validation de la progression du consumer group : lag égal à 0.

**État de la base au 29 décembre 2026 :** 8 événements dans `raw.traffic_events`.

## 5. Points restant à développer

- Structurer les producteurs de données réels.
- Étudier et intégrer les flux GTFS / GTFS-RT STAS et TCL.
- Développer les stratégies de gestion des erreurs et des messages invalides.
- Structurer les traitements `staging` et `analytics`.
- Intégrer les données de mobilité douce, trafic, météo et qualité de l'air.
- Développer les analyses et visualisations.

## 6. Prochaine étape

Consolider la documentation technique et préparer l'intégration d'une première source de données réelle, avant d'étendre les flux.