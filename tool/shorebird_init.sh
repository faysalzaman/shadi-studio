#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -f shorebird.yaml ]]; then
  if ! grep -Eq '^[[:space:]]*app_id:[[:space:]]*[a-fA-F0-9-]+' shorebird.yaml; then
    echo 'An existing shorebird.yaml needs review. It has not been replaced.' >&2
    exit 1
  fi
  echo 'This project already has a Shorebird app ID. Skipping registration.'
else
  echo 'Sign in through Shorebird and select the organization that should own the new app.'
  shorebird login
  shorebird init --display-name 'Shaadi Wedding Card Maker'
fi
if [[ ! -s shorebird.yaml ]] || ! grep -q 'shorebird.yaml' pubspec.yaml; then
  echo 'Check shorebird.yaml and its entry under Flutter assets before releasing.' >&2
  exit 1
fi
puro flutter pub get
echo 'Keep shorebird.yaml and the updated pubspec.yaml together in version control.'
echo 'No release or patch has been uploaded.'
