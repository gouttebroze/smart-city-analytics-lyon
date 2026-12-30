# Smart City & Sustainable Mobility Analytics

## AXE Lyon -> Givors -> Vallée du Gier -> Saint-Etienne

A territorial data analytics to project focused on multimodal mobility, sustainable transport and environmental monitoring across the Lyon, Givors, la vallée du Gier and Saint-Étienne corridor.

> **Project status:** early implementation / proof of concept. The streaming-to-database path has previously been tested with synthetic events. Real-world source collectors and continuous ingestion are still to be implemented and validated.

---

## Table of contents

### English

- [1. Project overview](#1-project-overview)
- [2. Geographical scope](#2-geographical-scope)
- [3. Project objectives](#3-project-objectives)
- [4. Data sources](#4-data-sources)
- [5. Target architecture](#5-target-architecture)
- [6. Technology stack](#6-technology-stack)
- [7. Data model and quality principles](#7-data-model-and-quality-principles)
- [8. Analytics and use cases](#8-analytics-and-use-cases)
- [9. Roadmap](#9-roadmap)
- [10. Current status](#10-current-status)
- [11. Repository structure](#11-repository-structure)
- [12. Running the local environment](#12-running-the-local-environment)
- [13. Disclaimer](#13-disclaimer)

### Français

- [1. Présentation du projet](#1-présentation-du-projet)
- [2. Périmètre géographique](#2-périmètre-géographique)
- [3. Objectifs du projet](#3-objectifs-du-projet)
- [4. Sources de données](#4-sources-de-données)
- [5. Architecture cible](#5-architecture-cible)
- [6. Stack technique](#6-stack-technique)
- [7. Modèle de données et principes de qualité](#7-modèle-de-données-et-principes-de-qualité)
- [8. Analyses et cas d’usage](#8-analyses-et-cas-dusage)
- [9. Feuille de route](#9-feuille-de-route)
- [10. État actuel du projet](#10-état-actuel-du-projet)
- [11. Structure du dépôt](#11-structure-du-dépôt)
- [12. Lancement de l’environnement local](#12-lancement-de-lenvironnement-local)
- [13. Avertissement](#13-avertissement)

---

# English

## 1. Project overview

**Smart City & Sustainable Mobility Analytics** is a data engineering and analytics project designed to collect, store, process and analyse open data related to mobility and the environment.

The project focuses on the Lyon–Gier Valley–Saint-Étienne corridor. It aims to combine information from shared bicycles, public transport, rail services, road traffic, air quality and weather in order to produce territorial indicators and support evidence-based mobility analysis.

The project is also a hands-on portfolio demonstrating skills in Python, SQL, streaming data, geospatial databases, data quality and DevOps practices.

## 2. Geographical scope

![New scope map](./docs/illustrations/scope/perimetre.jpg)

---

![Schematic map of the Lyon–Saint-Étienne project corridor](./docs/images/geographical_scope.png)

The study area connects several urban areas and intermediate communities:

- **Lyon and its metropolitan area**
- **Givors**
- **The Gier Valley**, including Rive-de-Gier
- **Saint-Chamond**
- **Saint-Étienne and its metropolitan area**

This is a functional study corridor, not a claim that these places form a single administrative entity. The map is a schematic illustration of the project's geographical scope, not an official boundary map or a navigation map.

## 3. Project objectives

### Main objectives

1. Build a reproducible pipeline to collect and integrate real-world mobility and environmental datasets.
2. Study shared-bike availability and the use of lower-carbon mobility options.
3. Analyse public transport and rail service information across the study corridor.
4. Combine mobility observations with traffic, weather and air-quality measurements.
5. Design geospatial and temporal indicators that can support territorial comparisons.
6. Build a portfolio project that demonstrates the full path from data acquisition to analytics.

### Longer-term objectives

- Explore multimodal connections and potential interchanges between bicycle, public transport and rail.
- Estimate transport-related CO₂ emissions using documented methods and emission factors.
- Study the relationship between mobility, weather conditions and air-pollution episodes.
- Eventually evaluate forecasting models for pollution episodes, provided that sufficient historical data and robust validation are available.
- Explore decision-support scenarios, such as the potential impact of temporary incentives for public transport or shared mobility during pollution episodes.

Forecasts and policy scenarios are future research directions. They must not be presented as causal conclusions without an appropriate evaluation design.

## 4. Data sources

The following sources are candidates to investigate. Their actual availability, access conditions, update frequency, historical depth, geographic coverage and licences must be checked before integration.

| Domain | Candidate sources | Intended data |
|---|---|---|
| Shared bicycles | Vélo'v, VéliVert; GBFS feeds where available | Stations, bike availability, free docks and status |
| Public transport | TCL, STAS; GTFS and GTFS-Realtime where available | Stops, routes, trips, schedules and real-time updates |
| Rail | SNCF open-data services and relevant transport APIs | Timetables, journey updates and service alerts |
| Road traffic | Local and national open-data portals | Traffic counts, speeds and congestion indicators |
| Air quality | Atmo Auvergne-Rhône-Alpes and public datasets | Pollutant measurements and air-quality indicators |
| Weather | Météo-France and other documented open datasets | Temperature, wind, precipitation and humidity |
| Emissions | Documented emission-factor datasets | Estimated transport-related CO₂ emissions |

Useful discovery portals:

- [transport.data.gouv.fr](https://transport.data.gouv.fr/)
- [data.gouv.fr](https://www.data.gouv.fr/)
- [Data Grand Lyon](https://data.grandlyon.com/)
- [Atmo Auvergne-Rhône-Alpes](https://www.atmo-auvergnerhonealpes.fr/)
- [Météo-France](https://meteofrance.com/)

**Data governance:** each integrated dataset should have documented provenance, licence, collection timestamp, observation timestamp, units, geographic reference system, update frequency and known limitations. A source appearing in this table does not mean that its API or feed has already been connected.

## 5. Target architecture

![Target architecture diagram](docs/images/target_architecture.png)

The target pipeline is organised as follows:

1. **Sources:** open-data portals, APIs and real-time feeds.
2. **Python collectors:** retrieve, validate, normalize and timestamp incoming data.
3. **Redpanda:** transport and buffer events using a Kafka-compatible streaming platform.
4. **PostgreSQL / PostGIS:** persist raw observations and geospatial information.
5. **Data processing:** clean, standardize, enrich and aggregate datasets.
6. **Analytics and outputs:** SQL and Python analyses, geospatial indicators, maps and dashboards.
7. **Future extensions:** forecasting, scenario analysis, APIs and deployment.

The intended database layers are:

- `raw`: source-aligned records preserved with provenance.
- `staging`: normalized, validated and enriched records.
- `analytics`: analytical tables, indicators and aggregates.

## 6. Technology stack

| Area | Technologies |
|---|---|
| Programming | Python |
| Data manipulation | pandas, NumPy |
| Geospatial processing | GeoPandas, Shapely |
| Streaming | Redpanda (Kafka API compatible) |
| Database | PostgreSQL, PostGIS |
| Local infrastructure | Docker, Docker Compose, WSL2 / Linux |
| Querying | SQL |
| Testing | pytest (planned / to be expanded) |
| Future visualisation | Power BI, dashboards and web maps (to be selected) |
| Future deployment | VPS, after local pipeline validation |

The local Windows + WSL2 + Docker environment is the first deployment target. A VPS deployment is intentionally postponed until the local pipeline is stable, reproducible and documented.

## 7. Data model and quality principles

The data model will progressively cover entities such as:

- `transport_stops`
- `transport_routes`
- `transport_trips`
- `bike_stations`
- `bike_availability`
- `traffic_observations`
- `air_quality_observations`
- `weather_observations`
- `emission_estimates`
- `pollution_alerts`

Not all tables are implemented yet. The model will evolve according to the structure and quality of the actual source datasets.

### Data quality principles

- Preserve source identifiers and provenance.
- Distinguish observation time from collection time.
- Store timestamps consistently, preferably in UTC.
- Document units and conversions.
- Validate coordinates and use an explicit coordinate reference system.
- Detect duplicates, missing values and outliers.
- Keep raw source data separate from transformed analytical data.
- Record source licences and limitations.

## 8. Analytics and use cases

Potential analytical use cases include:

- Shared-bike availability by station, time and territory.
- Identification of areas or periods with low bicycle availability.
- Public transport and rail service monitoring.
- Spatial analysis of access to mobility services.
- Temporal comparison of mobility patterns across the corridor.
- Multimodal connection and interchange analysis.
- Comparison of mobility indicators with weather and air-quality observations.
- Estimation of transport-related emissions using explicit assumptions.

Potential indicators include data freshness, station availability rate, service-update frequency, transport coverage and temporal variation. Their definitions will be documented before publication.

## 9. Roadmap

| Phase | Main work | Status |
|---|---|---|
| 1. Local infrastructure | Docker, Redpanda, PostgreSQL/PostGIS and reproducible setup | Initial proof of concept tested; current state to be revalidated |
| 2. Shared-bike data | GBFS discovery, Vélo'v and VéliVert collectors, history | To implement and validate |
| 3. Rail and public transport | SNCF, TCL and STAS data integration | To investigate and implement |
| 4. Environmental data | Air quality, weather and traffic | To investigate and integrate |
| 5. Analytics | SQL indicators, geospatial analysis and visualisations | Planned |
| 6. Forecasting and decision support | Pollution forecasting and scenario analysis | Long-term objective |
| 7. Deployment | API, VPS and Android application exploration | Later stage |

## 10. Current status

The following proof-of-concept results were previously reported:

- A test event was published to the Redpanda topic `traffic.raw`.
- A Python consumer read the event.
- A record was inserted into PostgreSQL in `raw.traffic_events`.
- A PostGIS geometry was stored with SRID 4326.
- The local PostgreSQL service was previously exposed on port `5433`, and Redpanda on port `19092`.

These tests used synthetic test data. They demonstrate an initial streaming-to-database path, not a production-ready or continuously operating pipeline.

The Docker containers for the Smart City project were later reported as stopped during environment troubleshooting in December 2026. Their current status must be checked locally before further integration testing.

No real GBFS, SNCF, TCL, STAS, traffic, air-quality or weather collector is claimed as operational in this README.

## 11. Repository structure

Illustrative target structure (to be adapted to the actual repository):

```text
smart-city-analytics-lyon/
├── docs/
│   └── images/
│       ├── geographical_scope.png
│       └── target_architecture.png
├── infra/
│   └── docker-compose.yml
├── data/
│   ├── raw/
│   └── processed/
├── src/
│   └── smart_city/
│       ├── collectors/
│       ├── streaming/
│       ├── storage/
│       ├── processing/
│       └── analytics/
├── tests/
├── .env.example
├── pyproject.toml
└── README.md
```

This is a proposed structure, not a statement that every directory or file already exists.

## 12. Running the local environment

The local infrastructure is intended to run with Docker Compose from the project repository.

Before starting services:

1. Check that Docker Desktop and the WSL2 integration are running.
2. Open the repository from the Linux filesystem in WSL2, if that is the selected development setup.
3. Review the Compose configuration and required environment variables.
4. Start only the services defined by the current project configuration.
5. Check container health and service connectivity.
6. Run the project's tests before launching collectors.

Example commands (adjust paths and Compose filename to the actual repository):

```bash
docker compose -f infra/docker-compose.yml config
docker compose -f infra/docker-compose.yml up -d
docker compose -f infra/docker-compose.yml ps
```

Do not commit credentials, API tokens or private environment files. Use an `.env.example` containing placeholders.

## 13. Disclaimer

This repository is a learning and portfolio project. Data availability, source licences, API terms and service conditions must be checked before use. Analytical estimates are not official measurements. Any future pollution forecast or mobility recommendation will need explicit assumptions, validation and clear communication of uncertainty.

---

# Français

## 1. Présentation du projet

**Smart City & Sustainable Mobility Analytics** est un projet de Data Engineering et de Data Analytics consacré à la collecte, au stockage, au traitement et à l'analyse de données ouvertes liées à la mobilité et à l'environnement.

Le projet porte sur le corridor territorial Lyon – vallée du Gier – Saint-Étienne. Il vise à croiser des informations issues des vélos en libre-service, des transports collectifs, du ferroviaire, du trafic routier, de la qualité de l'air et de la météo afin de produire des indicateurs territoriaux et de faciliter l'analyse des mobilités.

Ce projet requière des compétences de Data Analyst transverses, de la conception  (modélisation de Bases de Données,  optimisation  SQL. streaming de données, bases géospatiales, qualité des données et pratiques DevOps. Mais outre

## 2. Périmètre géographique

![New scope map](./docs/illustrations/scope/perimetre.jpg)

---

![Carte schématique du périmètre Lyon–Saint-Étienne](docs/images/geographical_scope.png)

La zone d'étude relie plusieurs pôles urbains et territoires intermédiaires :

- **Lyon et sa métropole**
- **Givors**
- **La vallée du Gier**, notamment Rive-de-Gier
- **Saint-Chamond**
- **Saint-Étienne et sa métropole**

Il s'agit d'un corridor d'étude fonctionnel et non de l'affirmation que ces territoires constituent une seule entité administrative. La carte est une illustration schématique du périmètre, pas une carte officielle des limites administratives ni un outil de navigation.

## 3. Objectifs du projet

### Objectifs principaux

1. Construire une chaîne reproductible de collecte et d'intégration de données réelles de mobilité et d'environnement.
2. Étudier la disponibilité des vélos partagés et l'utilisation de mobilités moins carbonées.
3. Analyser les informations des transports collectifs et ferroviaires sur le corridor d'étude.
4. Croiser les observations de mobilité avec le trafic, la météo et les mesures de qualité de l'air.
5. Concevoir des indicateurs temporels et géospatiaux pour comparer les territoires.
6. Construire un projet portfolio illustrant le parcours complet, de l'acquisition des données à l'analyse.

### Objectifs à plus long terme

- Étudier les correspondances et les connexions multimodales entre vélo, transports collectifs et train.
- Estimer les émissions de CO₂ liées aux transports à partir de méthodes et de facteurs d'émission documentés.
- Étudier les relations entre mobilité, conditions météorologiques et épisodes de pollution.
- À terme, évaluer des modèles de prédiction des épisodes de pollution, sous réserve de disposer d'un historique suffisant et d'une validation robuste.
- Explorer des scénarios d'aide à la décision, par exemple l'impact potentiel d'incitations temporaires aux transports collectifs ou aux mobilités partagées pendant les épisodes de pollution.

Les prévisions et scénarios de politique publique constituent des pistes de recherche futures. Ils ne devront pas être présentés comme des conclusions causales sans protocole d'évaluation adapté.

## 4. Sources de données

Les sources suivantes sont des pistes à étudier. Leur disponibilité réelle, leurs conditions d'accès, leur fréquence de mise à jour, leur profondeur historique, leur couverture géographique et leurs licences doivent être vérifiées avant intégration.

| Domaine | Sources candidates | Données recherchées |
|---|---|---|
| Vélos partagés | Vélo'v, VéliVert ; flux GBFS lorsqu'ils existent | Stations, disponibilité des vélos, places libres et état des stations |
| Transports collectifs | TCL, STAS ; GTFS et GTFS-Realtime lorsqu'ils existent | Arrêts, lignes, trajets, horaires et mises à jour temps réel |
| Ferroviaire | Services open data SNCF et API de transport pertinentes | Horaires, mises à jour des trajets et alertes de service |
| Trafic routier | Portails open data locaux et nationaux | Comptages, vitesses et indicateurs de congestion |
| Qualité de l'air | Atmo Auvergne-Rhône-Alpes et jeux de données publics | Mesures de polluants et indicateurs de qualité de l'air |
| Météo | Météo-France et autres jeux de données documentés | Température, vent, précipitations et humidité |
| Émissions | Jeux de facteurs d'émission documentés | Estimations des émissions de CO₂ liées aux transports |

Portails utiles pour identifier les données :

- [transport.data.gouv.fr](https://transport.data.gouv.fr/)
- [data.gouv.fr](https://www.data.gouv.fr/)
- [Data Grand Lyon](https://data.grandlyon.com/)
- [Atmo Auvergne-Rhône-Alpes](https://www.atmo-auvergnerhonealpes.fr/)
- [Météo-France](https://meteofrance.com/)

**Gouvernance des données :** chaque jeu de données intégré devra être documenté : provenance, licence, date de collecte, date d'observation, unités, système de référence géographique, fréquence de mise à jour et limites connues. La présence d'une source dans ce tableau ne signifie pas que son API ou son flux est déjà connecté.

## 5. Architecture cible

![Schéma de l'architecture cible](docs/images/target_architecture.png)

La chaîne cible est organisée en plusieurs étapes :

1. **Sources :** portails open data, API et flux temps réel.
2. **Collecteurs Python :** récupération, validation, normalisation et horodatage des données.
3. **Redpanda :** transport et mise en tampon des événements avec une plateforme de streaming compatible avec l'API Kafka.
4. **PostgreSQL / PostGIS :** persistance des observations brutes et des informations géospatiales.
5. **Traitement des données :** nettoyage, standardisation, enrichissement et agrégation.
6. **Analyses et restitutions :** analyses SQL et Python, indicateurs géospatiaux, cartes et tableaux de bord.
7. **Extensions futures :** prédiction, simulation de scénarios, API et déploiement.

Les couches prévues dans la base de données sont :

- `raw` : données proches de la source, conservées avec leur provenance.
- `staging` : données normalisées, validées et enrichies.
- `analytics` : tables analytiques, indicateurs et agrégats.

## 6. Stack technique

| Domaine | Technologies |
|---|---|
| Programmation | Python |
| Manipulation des données | pandas, NumPy |
| Traitement géospatial | GeoPandas, Shapely |
| Streaming | Redpanda (compatible API Kafka) |
| Base de données | PostgreSQL, PostGIS |
| Infrastructure locale | Docker, Docker Compose, WSL2 / Linux |
| Requêtage | SQL |
| Tests | pytest (prévu / à développer) |
| Visualisation future | Power BI, tableaux de bord et cartes web (à choisir) |
| Déploiement futur | VPS, après validation de la chaîne locale |

L'environnement Windows + WSL2 + Docker constitue la première cible de développement et d'exécution. Le déploiement sur VPS est volontairement reporté jusqu'à ce que la chaîne locale soit stable, reproductible et documentée.

## 7. Modèle de données et principes de qualité

Le modèle de données couvrira progressivement des entités telles que :

- `transport_stops`
- `transport_routes`
- `transport_trips`
- `bike_stations`
- `bike_availability`
- `traffic_observations`
- `air_quality_observations`
- `weather_observations`
- `emission_estimates`
- `pollution_alerts`

Toutes ces tables ne sont pas encore implémentées. Le modèle évoluera en fonction de la structure et de la qualité des jeux de données réellement accessibles.

### Principes de qualité des données

- Conserver les identifiants et la provenance des sources.
- Distinguer l'heure d'observation de l'heure de collecte.
- Stocker les horodatages de manière cohérente, de préférence en UTC.
- Documenter les unités et les conversions.
- Valider les coordonnées et utiliser un système de référence explicite.
- Détecter les doublons, valeurs manquantes et valeurs aberrantes.
- Séparer les données brutes des données transformées pour l'analyse.
- Documenter les licences et les limites des sources.

## 8. Analyses et cas d'usage

Les cas d'usage analytiques envisagés comprennent :

- Disponibilité des vélos partagés par station, période et territoire.
- Identification des zones ou périodes où la disponibilité des vélos est faible.
- Suivi des services de transports collectifs et ferroviaires.
- Analyse géospatiale de l'accès aux services de mobilité.
- Comparaison temporelle des pratiques de mobilité sur le corridor.
- Analyse des correspondances et de l'intermodalité.
- Croisement des indicateurs de mobilité avec les observations météo et de qualité de l'air.
- Estimation des émissions liées aux transports, avec hypothèses explicites.

Les indicateurs potentiels comprennent la fraîcheur des données, le taux de disponibilité des stations, la fréquence des mises à jour de service, la couverture des transports et leurs variations temporelles. Leurs définitions seront documentées avant toute publication.

## 9. Feuille de route

| Phase | Travaux principaux | État |
|---|---|---|
| 1. Infrastructure locale | Docker, Redpanda, PostgreSQL/PostGIS et environnement reproductible | Premier prototype testé ; état actuel à revalider |
| 2. Données vélos partagés | Étude GBFS, collecteurs Vélo'v et VéliVert, historisation | À développer et valider |
| 3. Ferroviaire et transports collectifs | Intégration SNCF, TCL et STAS | À étudier et développer |
| 4. Données environnementales | Qualité de l'air, météo et trafic | À étudier et intégrer |
| 5. Analyses | Indicateurs SQL, analyses géospatiales et visualisations | Prévu |
| 6. Prédiction et aide à la décision | Prévision de la pollution et simulation de scénarios | Objectif à long terme |
| 7. Déploiement | API, VPS et étude d'une application Android | Étape ultérieure |

## 10. État actuel du projet

Les résultats suivants ont été communiqués lors des précédents tests du prototype :

- Un événement de test a été publié dans le topic Redpanda `traffic.raw`.
- Un consumer Python a lu cet événement.
- Un enregistrement a été inséré dans PostgreSQL dans `raw.traffic_events`.
- Une géométrie PostGIS a été enregistrée avec le SRID 4326.
- Le service PostgreSQL local avait été exposé sur le port `5433` et Redpanda sur le port `19092`.

Ces tests utilisaient des données synthétiques. Ils démontrent un premier fonctionnement de la chaîne streaming-vers-base de données, mais pas une ingestion continue ou prête pour la production.

Les conteneurs Docker du projet Smart City ont ensuite été signalés à l'arrêt lors du diagnostic de l'environnement en décembre 2026. Leur état doit être vérifié localement avant de reprendre les tests d'intégration.

Aucun collecteur réel GBFS, SNCF, TCL, STAS, trafic, qualité de l'air ou météo n'est déclaré opérationnel dans ce README.

## 11. Structure du dépôt

Structure cible indicative, à adapter à l'organisation réelle du dépôt :

```text
smart-city-analytics-lyon/
├── docs/
│   └── images/
│       ├── geographical_scope.png
│       └── target_architecture.png
├── infra/
│   └── docker-compose.yml
├── data/
│   ├── raw/
│   └── processed/
├── src/
│   └── smart_city/
│       ├── collectors/
│       ├── streaming/
│       ├── storage/
│       ├── processing/
│       └── analytics/
├── tests/
├── .env.example
├── pyproject.toml
└── README.md
```

Il s'agit d'une proposition d'organisation, et non de l'affirmation que tous ces dossiers et fichiers existent déjà.

## 12. Lancement de l'environnement local

L'infrastructure locale est prévue pour être lancée avec Docker Compose depuis le dépôt du projet.

Avant de démarrer les services :

1. Vérifier que Docker Desktop et l'intégration WSL2 fonctionnent.
2. Ouvrir le dépôt depuis le système de fichiers Linux de WSL2, si cette organisation est retenue.
3. Examiner la configuration Compose et les variables d'environnement nécessaires.
4. Démarrer uniquement les services définis dans la configuration réelle du projet.
5. Contrôler l'état des conteneurs et la connectivité des services.
6. Exécuter les tests du projet avant de lancer les collecteurs.

Exemples de commandes (adapter les chemins et le nom du fichier Compose au dépôt réel) :

```bash
docker compose -f infra/docker-compose.yml config
docker compose -f infra/docker-compose.yml up -d
docker compose -f infra/docker-compose.yml ps
```

Ne jamais versionner des identifiants, jetons API ou fichiers d'environnement privés. Utiliser un fichier `.env.example` contenant uniquement des valeurs fictives ou des placeholders.

## 13. Avertissement

Ce dépôt est un projet d'apprentissage et de portfolio. La disponibilité des données, les licences des sources, les conditions d'utilisation des API et les modalités d'accès doivent être vérifiées avant toute exploitation. Les estimations analytiques ne constituent pas des mesures officielles. Toute future prévision de pollution ou recommandation de mobilité devra reposer sur des hypothèses explicites, une validation et une communication claire des incertitudes.
