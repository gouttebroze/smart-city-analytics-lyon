# Architecture générale

## Table des matières

- [Flux cible](#flux-cible)
- [Couches de données](#couches-de-données)
- [Principes de conception](#principes-de-conception)
- [Périmètre fonctionnel](#périmètre-fonctionnel)

## Flux cible

```text
Sources ouvertes / API
        |
        v
Collecteurs Python
        |
        v
     Redpanda
        |
        v
 PostgreSQL / PostGIS
        |
        v
SQL / Python / GeoPandas
        |
        v
Analyses, cartes et tableaux de bord
        |
        v
Modèles prédictifs (étape ultérieure)
```

## Couches de données

- `raw` : données reçues, avec provenance et identifiants source.
- `staging` : normalisation, contrôles, dédoublonnage et conversions.
- `analytics` : indicateurs et jeux de données préparés pour l'analyse.

## Principes de conception

- Horodatages stockés en UTC.
- Distinguer heure d'observation, heure de collecte et heure d'ingestion.
- Conserver les identifiants externes et la provenance.
- Documenter unités, CRS, licences, fréquence de mise à jour et historique disponible.
- Séparer données observées, données estimées et résultats simulés.
- Prévoir la gestion des données manquantes, doublons et valeurs aberrantes.

## Périmètre fonctionnel

Le projet étudie un corridor de mobilité reliant Lyon, Givors, la vallée du Gier et Saint-Étienne. Il ne s'agit pas d'une entité administrative unique.

Sources prioritaires envisagées : vélos partagés Vélo'v et VéliVert (GBFS), ferroviaire SNCF, transports TCL et STAS (GTFS/GTFS-RT), puis environnement, météo et trafic.
