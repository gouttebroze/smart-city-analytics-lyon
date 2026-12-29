# Documentation continue — Smart City Analytics

**Dernière mise à jour : 29 décembre 2026**

## Table des matières

- [1. Objectif](#1-objectif)
- [2. Organisation](#2-organisation)
- [3. Fréquence et règles de taille](#3-fréquence-et-règles-de-taille)
- [4. Automatisation documentaire](#4-automatisation-documentaire)
- [5. Règles de qualité](#5-règles-de-qualité)
- [6. Installation et utilisation](#6-installation-et-utilisation)

## 1. Objectif

Conserver une documentation vérifiable, maintenable et proche du code.

Deux catégories de documents sont distinguées :

- **Documents de référence** : décrivent l'architecture, l'infrastructure, les traitements et l'état actuel du projet.
- **Journaux de suivi** : retracent les séances, les décisions, les commandes et les validations.

L'automatisation facilite le suivi sans remplacer la rédaction technique.

## 2. Organisation

```text
docs/
├── README.md
├── status.md
├── maintenance.md
├── architecture/
│   └── overview.md
├── infrastructure/
│   └── local-environment.md
├── ingestion/
│   └── kafka-postgres.md
├── operations/
│   └── runbook.md
├── quality/
│   └── validation.md
└── journal/
    ├── README.md
    └── YYYY-Www.md

scripts/
└── docs/
    └── update-docs.sh
```

### Rôle des fichiers

| Fichier | Responsabilité |
|---|---|
| `docs/README.md` | Index général, maintenu manuellement |
| `status.md` | Synthèse de l'état actuel |
| `maintenance.md` | Conventions documentaires |
| Documents techniques | Référence détaillée par domaine |
| `journal/YYYY-Www.md` | Historique hebdomadaire |
| `journal/README.md` | Index des journaux, généré automatiquement |
| `update-docs.sh` | Automatisation des opérations documentaires |

## 3. Fréquence et règles de taille

| Élément | Fréquence | Règle |
|---|---|---|
| Journal hebdomadaire | À chaque séance utile | Un fichier par semaine ISO |
| `status.md` | Après chaque jalon validé | Synthèse courte de l'état courant |
| Documentation technique | Après chaque changement validé | 150 à 300 lignes visées ; révision à 400 lignes |
| Index des journaux | À chaque exécution du script | Liens relatifs |
| Index général | Lors d'une évolution documentaire | Mise à jour manuelle |
| Revue documentaire | Mensuelle | Cohérence, liens et doublons |

### Principes de rédaction

- Viser environ 8 à 10 documents techniques permanents.
- Éviter de créer un fichier pour chaque commande ou petite correction.
- Regrouper les sujets cohérents.
- Privilégier les liens vers les documents spécialisés.
- Conserver les journaux hebdomadaires comme historique.
- Envisager des bilans mensuels lorsque le volume des journaux devient important.

## 4. Automatisation documentaire

Le script `scripts/docs/update-docs.sh` automatise certaines opérations documentaires.

### Fonctionnement vérifié

| Fonction | Comportement |
|---|---|
| Dossier des journaux | Création s'il est absent |
| Journal hebdomadaire | Création uniquement s'il n'existe pas |
| Journal existant | Conservation sans ajout automatique de séance |
| Index des journaux | Régénération de `docs/journal/README.md` |
| Instantané technique | Collecte uniquement avec `--snapshot` |
| Index général | `docs/README.md` conservé et jamais écrasé |

### Instantané technique

L'option `--snapshot` collecte notamment :

- l'état Git (`git status`, dernier commit) ;
- l'état des conteneurs Docker Compose ;
- la santé du cluster Redpanda ;
- les informations du topic `traffic.raw` ;
- l'état du consumer group ;
- le nombre d'événements dans PostgreSQL.

Les commandes sont limitées à la lecture des informations. L'instantané est ajouté au journal hebdomadaire courant.

Il constitue une photographie technique à un instant donné, et non une validation fonctionnelle complète.

### Tests réalisés le 29 décembre 2026

| Test | Résultat |
|---|---|
| Vérification syntaxique `bash -n` | Réussi |
| Option `--help` | Réussie |
| Première exécution | Réussie |
| Deuxième exécution sans doublon | Réussie |
| Génération de l'index hebdomadaire | Réussie |
| Option `--snapshot` | Réussie |
| Conservation de `docs/README.md` | Confirmée |

### Précautions

- Ne jamais écraser un document existant rédigé manuellement.
- Ne pas ajouter plusieurs séances vides à chaque exécution.
- Ne jamais afficher le contenu de `.env`.
- Ne jamais effectuer de commit ou de push Git.
- Ne jamais supprimer de volumes, topics ou données.
- Ne pas présenter un instantané technique comme une validation fonctionnelle.

## 5. Règles de qualité

1. Distinguer les informations **confirmées**, **à vérifier** et **proposées**.
2. Dater les validations techniques.
3. Conserver les commandes réellement exécutées.
4. Ne jamais inclure de secret, mot de passe, jeton ou valeur issue de `.env`.
5. Distinguer l'état d'un service de la validation complète du pipeline.
6. Conserver les limites connues et les résultats négatifs.
7. Utiliser des chemins relatifs pour les liens Markdown.
8. Vérifier les liens après toute réorganisation documentaire.
9. Éviter la duplication des explications entre les documents.

## 6. Installation et utilisation

Depuis la racine du dépôt :

```bash
chmod +x scripts/docs/update-docs.sh
```

**Mise à jour documentaire standard :**

```bash
./scripts/docs/update-docs.sh
```

**Consultation de l'aide :**

```bash
./scripts/docs/update-docs.sh --help
```

**Génération d'un instantané technique :**

```bash
./scripts/docs/update-docs.sh --snapshot
```

Après exécution :

```bash
git status --short
```

Relire les fichiers créés ou modifiés avant tout commit.

Aucune modification Git ne doit être réalisée automatiquement par le script.
