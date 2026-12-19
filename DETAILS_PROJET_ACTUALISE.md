
> fin nov., début déc. 2026, reprise du projet sous le nom suivant : 
# **Smart City & Sustainable Mobility Analytics**

---
## **Changement de périmètre important** : 
---
* **Désisions**: 
    + **étendre le scope initial à 2 villes, Lyon & Saint-Etienne, qui génèrent entre elles un flux de trajets de plus en plus important passant par l'axe principal de séparation, soit la ville de Givors et la Vallée du Gier.
    Raisons des mobilités sont nombreuses et tès diversifiérs, entre un secteur immobilié saturé, des tendances grandissantes de recherche d'habitation apportant qualité / confort de vie, 1 secteur ayant une offre / demande de travail croissant, contre un second décroissant, les différences entrainent des évolutions et font apparaitre des tendances qui ont un impact sur l'augmentations du trafic et l'évolutions des choix de mobilité, ce qui ns a conduit vers 4 types de données à analyser en priorité (selon facteurs en évolution, différences de coût de dépenses)**:

        + d'une analyse des mobilités de Lyon & de son agglomération **vers une plateforme d'analyse territoriale** des **mobilités durables** et de leur **impact environnemental**.

* L'objectif est de développer un projet professionnel, incluant un modèle entrainé avec les données reçues à des fin d'analyse, soit densité du trafic, météorologiques, et relevés de qualité de l'air, avec comme objectif de prévoir les pics de pollution. Pouvant être utilisé à des fins d'informations, d'alerte, de sensibilisation du public, de conseils permettant de réduire l'intensité des pics, et pouvant également être mis à disposition de différents pouvoir public, sous conditions de respect d'une charte à définir, et soumis à différents engagement d'intérêt public et au respects de valeurs de respect des différence (à prévoir une étude sur les licences permettant d'avoir un droit de véto, notament afin d'assurer l'interdiction à tout partis, organisations, et autres mouvement associé à l'êxtrème droite / RN debénéficier de l'acces à tout service associés au projets). Toutes collaboration de personnes ayant des compétences de Data Engineering / Data Analytics, SQL, Python, PostgreSQL/PostGIS, traitement de données temps réel et, dans une phase ultérieure, Machine Learning et IA, est encouragé, à définir selon l'avancé des issues.


1. Le périmètre actualisé










Lyon et métropole

Transports TCL, trafic routier, vélos en libre-service et qualité de l'air.












Saint-Étienne et métropole

Réseau STAS, mobilités, données territoriales et environnementales.












Vallée du Gier

Continuité territoriale entre Saint-Étienne et Lyon, déplacements et mobilité interurbaine.



Les grandes familles de données seront :
1. Mobilités collectives : STAS et TCL, notamment GTFS et GTFS-RT.
2. Mobilités douces : vélos en libre-service et autres services disponibles.
3. Trafic routier : circulation et congestion.
4. Environnement : qualité de l'air, polluants, émissions de CO₂ et seuils d'alerte.
5. Contexte : météo et données territoriales.
L'analyse prédictive des pics de pollution reste prévue, mais dans une phase ultérieure.

---
## 2. Où en sommes-nous techniquement ?
>état de référence issu des derniers tests:

| Composant                      | État         |
|--------------------------------|--------------|
| Docker                         | Validé       |
| Redpanda                       | Validé       |
| PostgreSQL 16                  | Validé       |
| PostGIS 3.5.2                  | Validé       |
| Producteur Python              | Testé        |
| Consommateur Python            | Testé        |
| Persistance JSONB              | Testée       |
| Géométrie SRID 4326            | Testée       |
| Collecteurs de données réelles | À développer |
| Modèle de données métier       | À définir    |
| Analyses et KPI                | À développer |
| Tableaux de bord               | À développer |

> **validation étape importante** : l'**infrastructure de streaming et de stockage fonctionne**.

---
## 3. La prochaine étape : construire le catalogue des sources de données

Avant de coder un new collecteur, on va identifier précisément les sources de données à exploiter, vérifier leur accessibilité et déterminer comment les intégrer ds l'architecture.

> **Pourquoi ?** car on va devoir faire **communiquer** des **sources très différentes** : horaires de transport, positions GPS, disponibilité de vélos, mesures de pollution, trafic et météo.

### Étape 1 — Inventaire des sources

**Voici le premier catalogue à constituer :**

| Domaine                 | Source à étudier                                 | Format / technologie   |
|-------------------------|--------------------------------------------------|------------------------|
| Transport Lyon          | TCL                                              | GTFS / GTFS-RT         |
| Transport Saint-Étienne | STAS                                             | GTFS / GTFS-RT         |
| Vélos Lyon              | Vélo'v                                           | API / données ouvertes |
| Vélos Saint-Étienne     | Services disponibles                             | API / données ouvertes |
| Qualité de l'air        | Atmo Auvergne-Rhône-Alpes                        | API / Open Data        |
| Météo                   | Source météorologique ouverte                    | API                    |
| Trafic                  | Données routières ouvertes                       | API / Open Data        |
| CO₂                     | Facteurs d'émission et données environnementales | Référentiels / calculs |

**chaque source doit être documenter :**
- URL et modalités d'accès.
- Licence et conditions de réutilisation.
- Quotas éventuels et coûts.
- Fréquence de mise à jour.
- Couverture géographique.
- Structure des données.
- Possibilité de récupérer de l'historique.

---
### Étape 2 — Définir un modèle de données commun

>**étape particulièrement importante**

**Ns devons pouvoir croiser les informations provenant de plusieurs territoires et fournisseurs**.


on va conserver la meme architecture :

**Sources externes**

---
STAS · TCL · Vélo'v · Atmo · Météo · Trafic
---
Collecteurs Python

API · GTFS · GTFS-RT · validation

---
Redpanda

Streaming et topics par domaine

PostgreSQL / PostGIS

raw → staging → analytics

---
Analytics & Data Visualisation

SQL · Python · KPI · Power BI

---
Machine Learning & IA

Prédiction · RAG · Agents IA · aide à la décision

---
Le modèle commun devra notamment prendre en compte :
- event_timestamp : date et heure de l'observation.
- source : fournisseur des données.
- territory : Lyon, Saint-Étienne ou Vallée du Gier.
- event_type : transport, trafic, pollution, météo, etc.
- geometry : localisation géographique.
- payload : données originales conservées en JSONB.

> à  adapter ensuite les tables métier aux spécificités de chaque domaine.

---
## 4. La feuille de route actualisée

1.** Phase 1 — Sources et modèle de données**
   À commencer maintenant
   Inventaire, licences, accès, modèle commun et stratégie d'intégration.

---
2. **Phase 2 — Mobilités collectives**
   Connecteurs STAS et TCL, GTFS statique, puis GTFS-RT si disponible.

---
3. **Phase 3 — Mobilités douces et environnement**
   Vélos, qualité de l'air, météo, trafic et données CO₂.

---
4. **Phase 4 — Data Engineering**
   Automatisation, contrôles qualité, historisation, orchestration et fiabilité des pipelines.

---
5. **Phase 5 — Data Analytics**
   KPI, analyses temporelles et géospatiales, comparaison territoriale, tableaux de bord.

---
6. **Phase 6 — Intelligence artificielle**
   Prévision des pics de pollution, modèles prédictifs, RAG et agents IA.

---
7. **Phase 7 — Déploiement professionnel**
   VPS, documentation, tests, supervision et présentation du portfolio.

---
## 5. A faire

- 1) on va déjà réaliser le **1er livrable de conception** : soit le **catalogue technique des sources de données** (*une référence pour tout le développement ultérieur sur laquelle s'appuyer*).

**1ere priorité** : les sources de la **STAS**, suivi du **TCL** (*les transports collectifs constituent le socle du nouveau positionnement du projet*).

Puis, **mettre en place le premier connecteur Python** en commençant par le **GTFS statique**, avant de passer au **temps réel**.

>règle importante : nous ne considérerons une source comme intégrable que lorsque son accès, sa licence et ses caractéristiques auront été vérifiés. Nous ne déclarerons aucun connecteur opérationnel avant d'avoir exécuté et validé ses tests.

- commencer par les sources **STAS**, puis **TCL** et des **mobilités douces**, avec leurs accès officiels, leurs formats, leurs licences et leur potentiel d'exploitation dans notre architecture.