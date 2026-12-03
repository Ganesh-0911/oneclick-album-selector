#!/bin/zsh
# OneClick Studio album selection utility. SPDX-License-Identifier: MIT
set -u
folder=$(osascript -e 'POSIX path of (choose folder with prompt "Choose the folder containing your photos")') || exit 0
names=$(osascript -e 'text returned of (display dialog "Paste exact filenames including extensions, separated by commas or new lines." default answer "" with title "OneClick Album Selector")') || exit 0
out="${folder}Use"
if ! mkdir -p "$out" || [[ -L "$out" ]]; then
  echo "Cannot safely use destination folder."
  exit 1
fi
while IFS= read -r entry; do
  name=$(print -r -- "$entry" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  [[ -z "$name" ]] && continue
  if [[ "$name" == */* || ! -f "${folder}${name}" ]]; then
    print -r -- "Missing or invalid: $name"
  elif [[ -e "$out/$name" || -L "$out/$name" ]]; then
    print -r -- "Already exists: $name"
  elif cp -n "${folder}${name}" "$out/$name"; then
    print -r -- "Copied: $name"
  else
    print -r -- "Copy failed: $name"
  fi
done < <(print -r -- "$names" | tr ',\r' '\n\n')
open "$out"
