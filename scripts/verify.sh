#!/usr/bin/env bash
# Report how closely this machine matches omarchy_personal.
set -uo pipefail

fail=0
check() {
  local label="$1"; shift
  if "$@" >/dev/null 2>&1; then
    printf '  ok   %s\n' "$label"
  else
    printf '  FAIL %s\n' "$label"
    fail=$((fail + 1))
  fi
}

printf 'Defaults\n'
check 'theme = ethereal' bash -c '[[ $(omarchy theme current) == Ethereal ]]'
check 'browser = chrome' bash -c '[[ $(omarchy default browser) == chrome ]]'
check 'terminal = foot' bash -c '[[ $(omarchy default terminal) == foot ]]'
check 'editor = nvim' bash -c '[[ $(omarchy default editor) == nvim ]]'
check 'agent = opencode' bash -c '[[ $(omarchy default agent) == opencode ]]'

printf '\nPackages\n'
for pkg in vulkan-radeon fwupd omasnap owe vi disktree-bin tailscale podman crun \
           google-chrome brave-origin-bin ladybird-bin antigravity antigravity-cli \
           opencode opencode-desktop playwright-cli uv folio omaview papers freebuff \
           fcitx5-mozc fcitx5-hangul fcitx5-chinese-addons fcitx5-chewing; do
  check "$pkg installed" pacman -Q "$pkg"
done
for pkg in aether cliamp libreoffice-fresh pinta obsidian omacut monologue omacalc \
           omawrite hype signed fantasi flowtunes obs-studio xournalpp openai-codex; do
  check "$pkg removed" bash -c "! pacman -Q $pkg >/dev/null 2>&1"
done

printf '\nPlugins\n'
for id in typecraft.omacast expose.window-overview io.github.swaits.freespace omaplug \
          jankeesvw.notification-center gabriel.dock; do
  check "$id present" bash -c "omarchy plugin list --json | jq -e --arg id '$id' 'any(.[]; .id == \$id)'"
done
check 'stock dock enabled' bash -c "omarchy plugin list --json | jq -e 'any(.[]; .id == \"omarchy.dock\" and .enabled)'"

printf '\nConfig and tooling\n'
for path in ~/.config/omarchy/shell.json ~/.config/omarchy/shell.toml \
            ~/.config/omarchy/defaults/agent \
            ~/.config/omarchy/hooks/theme-set.d/10-owe-sync \
            ~/.config/hypr/bindings.lua ~/.config/hypr/hyprland.lua ~/.config/hypr/omacast.lua; do
  check "$path exists" test -f "$path"
done
check 'shell.json parses' jq -e . ~/.config/omarchy/shell.json
check 'gws 0.22.5 in PATH' bash -c 'gws --version 2>/dev/null | grep -q 0.22.5'
check 'gh installed' command -v gh
check 'forgejo-cli installed (fj)' command -v fj
for app in Gmail 'Google Contacts' 'Google Maps' 'Google Messages' 'Google Photos' X; do
  check "launcher: $app" test -f "$HOME/.local/share/applications/$app.desktop"
done

printf '\n%d check(s) failed\n' "$fail"
exit $(( fail > 0 ))
