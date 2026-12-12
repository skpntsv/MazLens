#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 || ! "$1" =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
  echo 'Expected a stable vMAJOR.MINOR.PATCH tag and APK output metadata' >&2
  exit 1
fi

jq -er --arg version "${1#v}" '
  select(
    .applicationId == "app.mazlens" and .variantName == "release" and
    (.elements | length) == 1 and
    .elements[0].versionName == $version and
    (.elements[0].versionCode | type) == "number" and
    .elements[0].versionCode > 0 and .elements[0].versionCode <= 2100000000 and
    (.elements[0].versionCode | floor) == .elements[0].versionCode and
    .elements[0].outputFile == "app-release-unsigned.apk"
  ) | "version=\(.elements[0].versionName)\nversion_code=\(.elements[0].versionCode)"
' "$2" || {
  echo 'Release tag and APK metadata are invalid or do not match' >&2
  exit 1
}
