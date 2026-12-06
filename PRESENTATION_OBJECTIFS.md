# **Smart City & Sustainable Mobility Analytics**

> Voici la présentation du nouveau projet, sous son nouveau nom : 
*   **Smart City & Sustainable Mobility Analytics**.

**Changement de scope / périmètre** : l'analyse s'étend de Lyon jusqu'à Saint-Etienne, avec la vallée du gier afin de livrer une plateforme d'analyse territoriale des mobilités durables et de leur impact environnemental. 

* la création de cette appli compétences en Data Engineering, Data Analytics, SQL, Python, PostgreSQL/PostGIS, traitement de données temps réel et, dans une phase ultérieure, Machine Learning et IA.

## Le périmètre actualisé

![nouveau scope](./docs/illustrations/scope/perimetre.jpg)

Le **périmètre** actualisé couvre **Lyon et métropole, Givors, Saint-Étienne et métropole, ainsi que la Vallée du Gier**

---
**Lyon et métropole**

> Données à analyser: Transports TCL, trafic routier, vélos en libre-service et qualité de l'air.

---
**Saint-Étienne et métropole**

> Données à analyser: Réseau STAS, mobilités, données territoriales et environnementales.

---
**Givors & la Vallée du Gier**

> Données à analyser: Continuité territoriale entre Saint-Étienne et Lyon, déplacements et mobilité interurbaine.

---
## **Livrable 01 — Catalogue des sources de données**

> 02 décembre 2026

* **quatre sources de données** intéressantes pour démarrer le projet : 
    - les **réseaux STAS** et **TCL**
    - les **systèmes VéliVert** et **Vélo'v**.

* **les deux territoires disposent de données ouvertes de mobilité en temps réel**, ce qui nous permet de construire une première chaîne de collecte réellement multimodale.

## **1. Transports collectifs : STAS et TCL**

[Saint-Étienne : le réseau STAS gratuit et renforcé pour le week-end - TL7, Télévision loire 7](https://images.openai.com/static-rsc-4/xQeonC1pxuyjadLsAEL8Zd-3J8XxLVrC60k3xrYCAs-eDP9nv0pKM1arYRUMjysIvUMmWxOz4uQuElHQ6liY2zmYqCjkFTfarT4I4EE_s1rUgEN6r8YWE66hA70YBAKN98-CCl4WhO6epdwa7R0sa_QJccusNKigkt1B4x3ctn8?purpose=inline)

**A. STAS — Saint-Étienne Métropole**

- Accès ouvert

- Licence Ouverte 2.0

- GTFS, GTFS-RT, NeTEx et Neptune.

- Mise à jour des horaires statiques : une à deux fois par semaine.

- Le flux temps réel GTFS-RT est également référencé.

Source : [Catalogue STAS – Point d'Accès National](https://transport.data.gouv.fr/datasets/horaires-du-reseau-stas?utm_source=chatgpt.com) · [Portail Open Data SEM](https://data.saint-etienne-metropole.fr/catalogue/df3d80d9-e01e-49ad-8591-b53c2d977d15?utm_source=chatgpt.com)

**Données identifiées dans le GTFS consulté le 02/12/2026**

| Indicateur       | Valeur            |
| ---------------- | ----------------- |
| Lignes           | 83                |
| Arrêts           | 2 266             |
| Tracés de lignes | Disponibles       |
| Correspondances  | 3 261             |
| Période couverte | 02/12/26–28/02/27 |

Source : [Détail technique du fichier GTFS STAS](https://transport.data.gouv.fr/resources/81023?locale=fr\&utm_source=chatgpt.com).

Attention : le GTFS-RT présente notamment des mises à jour de courses (trip_updates). Il faudra vérifier précisément les entités et leur fréquence avant de définir notre collecte temps réel.

[Lyon Metro Map - Lyon Metro Lines And Stations  - Ontheworldmap.com](https://images.openai.com/static-rsc-4/UvMyc9XsWO5S6zgQ4xpeJOCI2OlcNul7D0iy8xdAem8wg-8HiC2U2oZtDCY5qA64dA6-nasT2xVHB33MfSNU4Ror7jScCLIyodn6prUU8jxVUiluwcy9IpFCCILBeFoUcdmeg-aBt_F6QsfzAu5Q3S2qg0UU6LJuRJ5JiJs2-kg?purpose=inline)

**B. TCL — Métropole de Lyon**

- Authentification nécessaire

- Licence Mobilité

- GTFS, NeTEx et SIRI Lite.

- Couverture de l'offre de transport TCL, avec horaires et informations géographiques.

- Création d'un compte nécessaire sur la plateforme data.grandlyon.com.

Source : [Catalogue TCL – Point d'Accès National](https://transport.data.gouv.fr/datasets/horaires-theoriques-du-reseau-transports-en-commun-lyonnais?locale=fr\&utm_source=chatgpt.com).

**Première décision technique :** utiliser GTFS comme format commun de référence pour les deux réseaux. Nous pourrons ensuite exploiter GTFS-RT pour le temps réel et étudier SIRI Lite pour TCL.

Il faudra néanmoins contrôler les différences de couverture et de contenu entre les deux flux.

## **2. Mobilités douces : VéliVert et Vélo'v**

Les deux services proposent le standard **GBFS (General Bikeshare Feed Specification)**.

Ce qui ns permet de développer un **collecteur Python** relativement **générique** pour les **deux territoires**.

[Vélivert](https://images.openai.com/static-rsc-4/tadOVP7CdqUmSUniARLICn7Kuntja-6qVb-zPwAwT70c8zwnVZ0majsR6OdUJbfJdKtGJKOSDyPxKcjjgZlq4JdwEqKQ89GJDZW4LtRkphtoi07prwINglq9URYFrtOfumm7bflZg7e7vXT07qza4hk8_nFgwqMoeJn9grNRXFA?purpose=inline)

**C. VéliVert**

Accès ouvert

Licence Ouverte 2.0 · GBFS 2.2

Source : Saint-Étienne Métropole / Fifteen.

Flux de découverte actualisé toutes les 60 secondes.

[Catalogue VéliVert](https://transport.data.gouv.fr/datasets/flux-temps-reel-velivert?locale=fr\&utm_source=chatgpt.com) · [Détail des fichiers et flux](https://www.data.gouv.fr/datasets/flux-temps-reel-velivert?utm_source=chatgpt.com)

**Données disponibles**

- `system_information.json`
- `station_information.json`
- `station_status.json`
- `free_bike_status.json`
- `vehicle_types.json`
- `geofencing_zones.json`
- `system_pricing_plans.json`

Coordonnées géographiques WGS84 (EPSG:4326).

[Le nouveau Vélo'v est arrivé dans la Métropole de Lyon ! - La Métropole de Lyon](https://images.openai.com/static-rsc-4/4qaweyKUQWn2ijWn32kZynVfLDi1_fGY6jolB4aU5YdLKjxrBs2e-MEISnCzkXPNhBEBP1w5IdQMlvl_WvE1qqEKV_eizhGal2P8jpNTMMNkeDH6PiY0NhQllBX7iDgFPCddAyEPYrTKaZjq9oirNX6s2W17mDMaA2hxKB6v6Os?purpose=inline)

**D. Vélo'v**

Accès ouvert

Licence Ouverte 2.0 · GBFS 3.0 et 2.3

Production : Métropole de Lyon / JCDecaux.

Données de stations, vélos disponibles et places libres.

[Catalogue Vélo'v](https://transport.data.gouv.fr/datasets/stations-velov-de-la-metropole-de-lyon-disponibilites-temps-reel?locale=fr\&utm_source=chatgpt.com) · [Référence du flux GBFS](https://mobilitydatabase.org/feeds/gbfs/gbfs-lyon?utm_source=chatgpt.com)

**Données disponibles**

- Informations des stations.
- Disponibilité des vélos.
- Disponibilité des emplacements.
- Caractéristiques du service.

Le producteur annonce un rafraîchissement des données chaque minute. Le flux GBFS est également référencé avec un intervalle de publication de 300 secondes sur le portail national : nous vérifierons les timestamps réels avant de fixer notre fréquence de collecte.

### **Comparaison technique**

| Critère          | VéliVert    | Vélo'v                    |
| ---------------- | ----------- | ------------------------- |
| Format           | GBFS        | GBFS                      |
| Version          | 2.2         | 3.0 / 2.3                 |
| Licence          | Ouverte 2.0 | Ouverte 2.0               |
| Temps réel       | Oui         | Oui                       |
| Localisation     | WGS84       | À contrôler dans les flux |
| Authentification | Flux ouvert | Flux ouvert               |

**Point d'attention :** les versions GBFS diffèrent. Notre collecteur devra normaliser les champs et gérer les éventuelles différences de structure plutôt que supposer que les deux flux sont identiques.

## **3. Architecture d'intégration**

Séparer les **collecteurs** par **standard** et non par ville pr éviter de dupliquer inutilement le code.

## **Collecte des mobilités**

**STAS**: 
GTFS / GTFS-RT

---
**TCL**: GTFS / SIRI Lite

---
**VéliVert**: GBFS 2.2

---
**Vélo'v**: GBFS 3.0 / 2.3

---
**Python Data Collectors**

Téléchargement · parsing · validation · normalisation

---
**Redpanda**

transport.raw · bikeshare.raw

---
**PostgreSQL / PostGIS**: raw → staging → analytics

---
pr les **topics**:

| Topic              | Contenu                         |
| ------------------ | ------------------------------- |
| `transport.raw`    | GTFS-RT et événements transport |
| `bikeshare.raw`    | Disponibilité des vélos         |
| `transport.static` | Imports GTFS statiques          |
| `mobility.events`  | Événements normalisés           |

**Conserver les données brutes pour pouvoir retraiter les flux sans perdre les informations originales**

## **4. Décisions techniques à retenir**

Validation suivantes:

| Sujet                | Décision                           |
| -------------------- | ---------------------------------- |
| Transport statique   | GTFS                               |
| Transport temps réel | GTFS-RT / SIRI selon disponibilité |
| Vélos                | GBFS                               |
| Géospatial           | PostGIS, SRID 4326                 |
| Historisation        | PostgreSQL                         |
| Streaming            | Redpanda                           |
| Langage de collecte  | Python                             |
| Licence privilégiée  | Licence Ouverte 2.0                |

**Précision**: le **GTFS statique** ne doit pas être **republié continuellement dans Redpanda**. Ns le traiterons comme un **import versionné et historisé**. **Redpanda** sera **prioritairement** utilisé pour les **flux temps réel et les événements**.

## **5. Notre prochaine tâche concrète**

> Priorité 1 — STAS GTFS

Ns allons commencer par la STAS (TCL par la suite), le plus simple car en open-datas, avec fichier GTFS directement téléchargeable.

Séquence de travail :

1. Télécharger le GTFS STAS.
2. Examiner les fichiers CSV contenus dans l'archive ZIP.
3. Vérifier les relations entre `routes.txt`, `trips.txt`, `stops.txt`, `stop_times.txt` et `shapes.txt`.
4. Charger les données dans une première zone `raw` de PostgreSQL.
5. Contrôler les coordonnées géographiques et créer les géométries PostGIS.
6. Préparer les premières requêtes SQL d'analyse du réseau.

**Ressource de départ**

**GTFS STAS – 2 décembre 2026**

Archive ZIP · 6,33 Mo · Licence Ouverte 2.0

Disponible

[Consulter et télécharger le fichier GTFS STAS](https://transport.data.gouv.fr/resources/81023?locale=fr\&utm_source=chatgpt.com)

### **Avant de coder : vérification environnement**

Depuis terminal Ubuntu WSL, cloner le projet pr travailler directement dans l'environnement Linux :

```sh
git clone ...
cd ~/...
git status
docker ps
```

---
## Intégration du premier jeu de données de la STAS 

- implémentation d'un script, 
- suivi de l'explication du code, 
- écriture des tests et validation des résultats
- attention particulère porté sur les tests unitaire: 
    + s'assurer que les tests unitaire reproduise un seul et même comportement, et que les tests des fonctions ayant un retour toujours des valeurs identiques et cohérentes, les fonctions sont testée soit entièrement isolée

Notre objectif est de construire une vraie chaîne Data Engineering exploitable, et pas simplement de télécharger quelques fichiers pour faire des graphiques.
