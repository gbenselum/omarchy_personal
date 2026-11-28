#!/usr/bin/env bash
# Refresh the captured config and transaction log from the current machine.
# Run from anywhere; edits the repo in place. Review with git diff before committing.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

cp ~/.config/omarchy/shell.json "$ROOT/config/omarchy/shell.json"
cp ~/.config/omarchy/shell.toml "$ROOT/config/omarchy/shell.toml"
cp ~/.config/omarchy/defaults/agent "$ROOT/config/omarchy/defaults/agent"
cp ~/.config/omarchy/hooks/theme-set.d/10-owe-sync "$ROOT/config/omarchy/hooks/theme-set.d/10-owe-sync"
cp ~/.config/hypr/bindings.lua "$ROOT/config/hypr/bindings.lua"
cp ~/.config/hypr/hyprland.lua "$ROOT/config/hypr/hyprland.lua"
cp ~/.config/hypr/omacast.lua "$ROOT/config/hypr/omacast.lua"

for app in Gmail 'Google Contacts' 'Google Maps' 'Google Messages' 'Google Photos' X; do
  cp "$HOME/.local/share/applications/$app.desktop" "$ROOT/config/applications/$app.desktop"
done

cp -a ~/.config/omarchy/plugins/gabriel.dock/. "$ROOT/plugins/gabriel.dock/"

grep -E "\[PACMAN\] Running '[^']*(pacman|yay)" /var/log/pacman.log \
  | grep -v 'pacman -b /mnt' \
  | sed 's/^\[[^]]*\] //' > "$ROOT/manifests/pacman-transactions.txt"

printf 'Refreshed config, dock plugin, and pacman transactions.\n'
printf '\nCurrent plugin commits (update manifests/plugins.toml if they changed):\n'
for id in typecraft.omacast expose.window-overview io.github.swaits.freespace omaplug \
          jankeesvw.notification-center; do
  dir="$HOME/.config/omarchy/plugins/$id"
  if [[ -d "$dir/.git" ]]; then
    printf '  %-32s %s\n' "$id" "$(git -C "$dir" rev-parse HEAD)"
  fi
done
printf '\nCurrent defaults: theme=%s browser=%s terminal=%s editor=%s agent=%s\n' \
  "$(omarchy theme current)" "$(omarchy default browser)" "$(omarchy default terminal)" \
  "$(omarchy default editor)" "$(omarchy default agent)"
