#!/usr/bin/env bash
# Печатает раздел CHANGELOG.md для указанной версии (без заголовка).
# Использование: tool/release_notes.sh 1.2.0 [CHANGELOG.md]
set -euo pipefail

version="${1:?usage: $0 <version> [changelog]}"
changelog="${2:-CHANGELOG.md}"

notes="$(awk -v ver="$version" '
  /^## \[/ {
    if (found) exit
    if (index($0, "## [" ver "]") == 1) { found = 1; next }
  }
  /^\[[^]]+\]: / { if (found) exit }
  found { print }
' "$changelog" | sed -e '/./,$!d' | sed -e ':a' -e '/^\n*$/{$d;N;ba' -e '}')"

if [ -z "$notes" ]; then
  echo "В $changelog нет раздела для версии $version" >&2
  exit 1
fi
printf '%s\n' "$notes"
