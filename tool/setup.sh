#!/usr/bin/env bash
# From anywhere on macOS or Linux, run bash /path/to/shaadi_studio/tool/setup.sh
set -euo pipefail
cd "$(dirname "$0")/.."
env_name=shaadi
flutter_version=3.50.3
if [[ $# -gt 1 || ( $# -eq 1 && "$1" != "--skip-shorebird" ) ]]; then
  echo 'Run bash tool/setup.sh [--skip-shorebird]' >&2
  exit 2
fi
if ! command -v puro >/dev/null; then
  export PATH="$HOME/.puro/bin:$PATH"
fi
if ! command -v puro >/dev/null; then
  echo 'Install Puro from https://puro.dev and reopen Terminal.' >&2
  exit 1
fi
echo 'Milestone 1 — Flutter environment and dependencies'
environments=$(puro --json ls)
if ! grep -Eq '"name"[[:space:]]*:[[:space:]]*"shaadi"' <<<"$environments"; then
  puro create "$env_name" "$flutter_version"
fi
puro use "$env_name" --no-vscode --no-intellij
actual=$(puro flutter --version --machine)
if ! grep -Eq '"(frameworkVersion|flutterVersion)"[[:space:]]*:[[:space:]]*"3\.50\.3"' <<<"$actual"; then
  echo "Your existing Puro environment $env_name uses a different Flutter version. This project uses $flutter_version. No SDK was overwritten." >&2
  exit 1
fi
puro flutter pub get --enforce-lockfile
puro flutter gen-l10n

echo 'Milestones 2 and 3 — Check the editor, storage and export'
puro flutter analyze --no-pub
puro flutter test --no-pub
if [[ "${1:-}" == "--skip-shorebird" ]]; then
  echo 'Local setup complete. Run puro flutter run with your Android device connected.'
  exit 0
fi
if ! command -v shorebird >/dev/null; then
  export PATH="$HOME/.shorebird/bin:$PATH"
fi
command -v shorebird >/dev/null || { echo 'Install the Shorebird CLI from https://docs.shorebird.dev and run setup again.' >&2; exit 1; }
echo 'Milestone 4 — Android debug build and Shorebird'
# This also prepares the local Android SDK paths used by Gradle during init.
puro flutter build apk --debug --no-pub
bash tool/shorebird_init.sh
echo 'Ready. Run puro flutter run with your Android device connected.'
