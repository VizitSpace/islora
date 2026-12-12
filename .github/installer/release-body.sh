#!/bin/bash
# The text of the release of a version: .github/installer/release-body.md when its first line names
# this version, otherwise made from the notes of downloads/latest.json (Russian, Ukrainian, English).
set -e
ver="$1"
dir="$(cd "$(dirname "$0")" && pwd)"
latest="${2:-$dir/../../downloads/latest.json}"
if [ -f "$dir/release-body.md" ] && head -n 1 "$dir/release-body.md" | grep -qF "$ver"; then
  cat "$dir/release-body.md"
  exit 0
fi
jq -r --arg v "$ver" '
  (.notes // []) | map(select(.v == $v)) | .[0] // {} |
  "## Что нового в ISLORA \($v)\n\n" + ((.ru // .items // []) | map("- " + .) | join("\n")) +
  (if (.uk // []) | length > 0 then "\n\n<details><summary>Українська</summary>\n\n" + (.uk | map("- " + .) | join("\n")) + "\n</details>" else "" end) +
  (if (.en // []) | length > 0 then "\n\n<details><summary>English</summary>\n\n" + (.en | map("- " + .) | join("\n")) + "\n</details>" else "" end)
' "$latest"
printf '\n\n### Установка\nСкачайте **ISLORA_Setup_%s.exe** ниже и запустите. Если ISLORA уже стоит, она предложит обновиться сама — настройки сохранятся.\n\nВопросы и идеи — в нашей группе: https://t.me/VizitSpace\n\nISLORA бесплатна. © VizitSpace\n' "$ver"
