#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
guard="$root/.github/scripts/check-release.sh"
temporary="$(mktemp -d)"
trap 'rm -f "$temporary/metadata.json"; rmdir "$temporary"' EXIT

valid='{
  "applicationId": "app.mazlens",
  "variantName": "release",
  "elements": [{
    "versionName": "0.9.0",
    "versionCode": 14,
    "outputFile": "app-release-unsigned.apk"
  }]
}'

metadata() {
  jq "$1" <<< "$valid" > "$temporary/metadata.json"
}

reject() {
  if bash "$guard" "$1" "$temporary/metadata.json" >/dev/null 2>&1; then
    echo "Unexpected acceptance: $1 / $2" >&2
    exit 1
  fi
}

metadata '.'
result="$(bash "$guard" v0.9.0 "$temporary/metadata.json")"
[[ "$result" == $'version=0.9.0\nversion_code=14' ]]

for tag in '0.9.0' 'v00.9.0' 'v0.9' 'v0.9.0-beta' 'v0.9.0;echo unsafe'; do
  reject "$tag" 'invalid tag'
done

for mutation in \
  '.applicationId = "other.app"' \
  '.variantName = "debug"' \
  '.elements = []' \
  '.elements += .elements' \
  '.elements[0].versionName = "0.8.0"' \
  '.elements[0].versionCode = 0' \
  '.elements[0].versionCode = -1' \
  '.elements[0].versionCode = 14.5' \
  '.elements[0].versionCode = "14"' \
  '.elements[0].versionCode = 2100000001' \
  '.elements[0].outputFile = "../../other.apk"'; do
  metadata "$mutation"
  reject v0.9.0 "$mutation"
done

echo '{' > "$temporary/metadata.json"
reject v0.9.0 'malformed JSON'
echo 'Release metadata guard checks passed'
