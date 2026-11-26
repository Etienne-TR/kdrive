#!/usr/bin/env bash
# Met sources.json à la dernière version de kDrive publiée par Infomaniak
# (canal production, Linux amd64), en interrogeant la même API que la mise à
# jour intégrée de l'appli. Infomaniak ne signe pas ses AppImages : on se fie
# à cette API (HTTPS) pour l'adresse et le SHA256, que Nix revérifie au
# téléchargement. Seule une version plus récente que l'actuelle est retenue.
#
# Usage : scripts/update.sh (dans `nix develop`, ou avec curl, jq et nix dans
# le PATH). Code 0, sources.json écrit seulement s'il change.
set -euo pipefail

api="https://api.infomaniak.com/1/app-information/applications/version/no-auth"
root="$(cd "$(dirname "$0")/.." && pwd)"

die() { echo "erreur : $*" >&2; exit 1; }

json=$(curl -fsS --retry 3 -G "$api" \
  --data-urlencode appId=com.infomaniak.drive \
  --data-urlencode channel=production \
  --data-urlencode platform=linux-amd \
  --data-urlencode store=kStore \
  --data-urlencode name=com.infomaniak.drive)
[ "$(jq -r .result <<<"$json")" = success ] || die "réponse inattendue : $json"

version=$(jq -r '.data.tag + "." + .data.build_version' <<<"$json")
url=$(jq -r .data.download_link <<<"$json")
sha=$(jq -r .data.checksum <<<"$json")
[[ "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]] || die "version inattendue : $version"
[[ "$url" == https://download.storage.infomaniak.com/* ]] || die "adresse inattendue : $url"
[[ "$sha" =~ ^[0-9a-f]{64}$ ]] || die "empreinte inattendue : $sha"

current=$(jq -r .version "$root/sources.json")
if [ "$current" = "$version" ]; then
  echo "Déjà à jour : $version"
  exit 0
fi
if [ "$(printf '%s\n%s\n' "$current" "$version" | sort -V | tail -1)" != "$version" ]; then
  echo "Version annoncée ($version) plus ancienne que l'actuelle ($current) : ignorée"
  exit 0
fi
jq -n --arg v "$version" --arg u "$url" --arg h "$(nix hash convert --hash-algo sha256 --to sri "$sha")" \
  '{version: $v, url: $u, hash: $h}' >"$root/sources.json"
echo "kDrive : $current -> $version"
