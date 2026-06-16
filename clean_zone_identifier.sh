#!/usr/bin/env bash
#
# clean_zone_identifier.sh
# Supprime tous les fichiers "Zone.Identifier" trouvés récursivement
# dans le répertoire personnel (~).
#
# Usage :
#   ./clean_zone_identifier.sh          # demande confirmation avant de supprimer
#   ./clean_zone_identifier.sh -n       # dry-run : liste les fichiers sans rien supprimer
#   ./clean_zone_identifier.sh -y       # supprime sans demander de confirmation

set -euo pipefail

TARGET_DIR="${HOME}"
DRY_RUN=false
ASSUME_YES=false

while getopts "ny" opt; do
  case "$opt" in
    n) DRY_RUN=true ;;
    y) ASSUME_YES=true ;;
    *) echo "Option inconnue. Usage: $0 [-n] [-y]" >&2; exit 1 ;;
  esac
done

echo "Recherche des fichiers '*Zone.Identifier*' dans : $TARGET_DIR"
echo

# On utilise un tableau pour stocker les fichiers trouvés (gère les espaces/accents)
mapfile -d '' -t files < <(find "$TARGET_DIR" -type f -iname "*Zone.Identifier*" -print0)

if [ "${#files[@]}" -eq 0 ]; then
  echo "Aucun fichier Zone.Identifier trouvé."
  exit 0
fi

echo "Fichiers trouvés (${#files[@]}) :"
printf '  %s\n' "${files[@]}"
echo

if $DRY_RUN; then
  echo "Mode dry-run (-n) : aucun fichier supprimé."
  exit 0
fi

if ! $ASSUME_YES; then
  read -r -p "Supprimer ces fichiers ? [o/N] " reponse
  case "$reponse" in
    [oOyY]) ;;
    *) echo "Annulé."; exit 0 ;;
  esac
fi

for f in "${files[@]}"; do
  rm -f -- "$f"
done

echo "Terminé : ${#files[@]} fichier(s) supprimé(s)."