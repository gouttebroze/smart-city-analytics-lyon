
#!/usr/bin/env bash
# Mise à jour documentaire Smart City Analytics.
# Par défaut : initialise le journal hebdomadaire et régénère son index.
# Option --snapshot : ajoute un instantané technique en lecture seule.

set -Eeuo pipefail

# --------------------------------------------------
# CHEMINS DU PROJET
# --------------------------------------------------

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

DOCS="$ROOT/docs"
JOURNAL="$DOCS/journal"

mkdir -p "$JOURNAL"

# --------------------------------------------------
# DATE ET JOURNAL HEBDOMADAIRE
# --------------------------------------------------

DATE="$(date '+%Y-%m-%d %H:%M:%S %Z')"
YEAR="$(date '+%G')"
WEEK="$(date '+%V')"

WEEK_FILE="$JOURNAL/${YEAR}-W${WEEK}.md"
SNAPSHOT=false

if [[ "${1:-}" == "--snapshot" ]]; then
    SNAPSHOT=true
elif [[ "${1:-}" == "--help" ]]; then
    echo "Usage : $0 [--snapshot]"
    echo "Sans option : initialise le journal et actualise son index."
    echo "--snapshot : ajoute un instantané technique au journal."
    exit 0
elif [[ $# -gt 0 ]]; then
    echo "Option inconnue : $1" >&2
    echo "Utiliser --help pour consulter les options." >&2
    exit 1
fi

# Créer le journal uniquement s'il n'existe pas.
if [[ ! -f "$WEEK_FILE" ]]; then
    cat > "$WEEK_FILE" <<EOF
# Journal de suivi — ${YEAR}-W${WEEK}

## Objectifs de la semaine

À compléter.

## Actions réalisées

À compléter avec les actions réellement effectuées.

## Résultats confirmés

À compléter.

## Points à vérifier / blocages

À compléter.

## Prochaine étape

À compléter.
EOF
    echo "Journal créé : $WEEK_FILE"
else
    echo "Journal existant conservé : $WEEK_FILE"
fi

# --------------------------------------------------
# INSTANTANÉ TECHNIQUE OPTIONNEL
# --------------------------------------------------

if [[ "$SNAPSHOT" == true ]]; then
    {
        echo
        echo "---"
        echo
        echo "## Instantané technique — $DATE"
        echo
        echo "Lecture seule : résultats des commandes au moment de l'exécution."
        echo
        echo '```text'
        echo "Date : $DATE"
        echo
        echo '$ git status --short'
        git -C "$ROOT" status --short 2>&1 || true
        echo
        echo '$ git log -1 --oneline'
        git -C "$ROOT" log -1 --oneline 2>&1 || true
        echo
        echo '$ docker compose -p smart_city_lyon ps'
        docker compose -p smart_city_lyon ps 2>&1 || true
        echo
        echo '$ docker exec smartcity_redpanda rpk cluster health'
        docker exec smartcity_redpanda rpk cluster health 2>&1 || true
        echo
        echo '$ docker exec smartcity_redpanda rpk topic describe traffic.raw -p'
        docker exec smartcity_redpanda rpk topic describe traffic.raw -p 2>&1 || true
        echo
        echo '$ docker exec smartcity_redpanda rpk group describe smartcity-postgres-writer --format json'
        docker exec smartcity_redpanda rpk group describe smartcity-postgres-writer --format json 2>&1 || true
        echo
        echo '$ SELECT COUNT(*) FROM raw.traffic_events'
        docker exec smartcity_postgres psql -U smartcity -d smartcity -Atc \
            'SELECT COUNT(*) FROM raw.traffic_events;' 2>&1 || true
        echo '```'
        echo
        echo '> Cet instantané est informatif. Il ne constitue pas, à lui seul, une validation fonctionnelle.'
        echo
    } >> "$WEEK_FILE"

    echo "Instantané ajouté au journal."
fi

# --------------------------------------------------
# INDEX DES JOURNAUX HEBDOMADAIRES
# --------------------------------------------------

INDEX="$JOURNAL/README.md"
TMP="$(mktemp)"

{
    echo "# Journal de suivi"
    echo
    echo "Index des journaux hebdomadaires du projet Smart City Analytics."
    echo
    echo "## Semaines"
    echo

    find "$JOURNAL" -maxdepth 1 -type f -name '20??-W??.md' -printf '%f\n' |
        sort -r |
        while IFS= read -r name; do
            printf -- '- [%s](%s)\n' "$name" "$name"
        done
} > "$TMP"

chmod 644 "$TMP"
mv "$TMP" "$INDEX"

echo
echo "Mise à jour documentaire terminée."
echo " - Journal : $WEEK_FILE"
echo " - Index : $INDEX"
echo "Aucun document principal n'a été écrasé."
echo "Aucun commit Git n'a été créé."
