#!/usr/bin/env bash
# Rebuild the omarchy_personal desktop on a fresh Omarchy install.
# Safe to re-run: existing config files are backed up before being replaced.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
PIN_PLUGINS="${PIN_PLUGINS:-1}"
ENABLE_CUSTOM_DOCK="${ENABLE_CUSTOM_DOCK:-0}"
BACKUP_DIR="$HOME/.config/omarchy_personal-backups/$(date +%Y%m%d-%H%M%S)"

case "${1:-}" in
  --dry-run) DRY_RUN=1 ;;
  -h|--help)
    sed -n '2,5p' "$0"
    echo "Usage: $0 [--dry-run]"
    echo "Env: PIN_PLUGINS=0|1 (default 1), ENABLE_CUSTOM_DOCK=0|1 (default 0)"
    exit 0 ;;
  "") ;;
  *) echo "Unknown argument: $1" >&2; exit 2 ;;
esac

run() {
  if (( DRY_RUN )); then
    printf '[dry-run]'; printf ' %q' "$@"; printf '\n'
  else
    "$@"
  fi
}

say() { printf '\n==> %s\n' "$*"; }

need() {
  command -v "$1" >/dev/null 2>&1 || { echo "Required command not found: $1" >&2; exit 1; }
}

backup() {
  local dst="$1"
  [[ -e "$dst" ]] || return 0
  (( DRY_RUN )) && return 0
  local backup="$BACKUP_DIR/${dst#"$HOME"/}"
  mkdir -p "$(dirname "$backup")"
  cp -a "$dst" "$backup"
}

copy_file() {
  local src="$1" dst="$2"
  backup "$dst"
  if (( DRY_RUN )); then
    printf '[dry-run] install -D -m 644 %s %s\n' "$src" "$dst"
  else
    install -D -m 644 "$src" "$dst"
  fi
}

need omarchy
need pacman
need curl
need jq

say 'Defaults and theme'
run omarchy default browser chrome
run omarchy default terminal foot
run omarchy default editor nvim
run omarchy default agent opencode
run omarchy theme set ethereal

say 'GitHub CLI (Omarchy-curated, passwordless in the local session)'
pacman -Q github-cli >/dev/null 2>&1 || run omarchy-pkg-add-curated github-cli

say 'Packages to add'
add_pkgs=(
  vulkan-radeon fwupd
  omasnap owe owe-lockfeed vi disktree-bin gliff xorg-xsetroot xorg-xrandr
  qtengine rtkit kmscon podman crun tailscale cmake
  omarchy-hyprland-titlebars omarchy-power-profiles-daemon omarchy-screensaver
  omarchy-local-ai omarchy-themes-loops omarchy-settings
  fcitx5-mozc fcitx5-hangul fcitx5-chinese-addons fcitx5-chewing
  google-chrome brave-origin-bin ladybird-bin
  opencode opencode-desktop antigravity antigravity-cli pi-coding-agent
  playwright-cli uv forgejo-cli
  folio omaview papers ghostscript xdg-user-dirs freebuff
)
missing=()
for pkg in "${add_pkgs[@]}"; do
  pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
done
if (( ${#missing[@]} )); then
  run omarchy pkg add "${missing[@]}"
fi

# These arrived as dependencies and were promoted to explicit during the app swap.
explicit=()
for pkg in papers ghostscript xdg-user-dirs; do
  pacman -Q "$pkg" >/dev/null 2>&1 && explicit+=("$pkg")
done
if (( ${#explicit[@]} )); then
  run sudo pacman -D --asexplicit "${explicit[@]}"
fi

say 'Packages to remove'
drop_pkgs=(
  tensaku dua-cli openai-codex obs-studio xournalpp
  evince sushi nautilus nautilus-python yaru-icon-theme imv mpv-mpris
  gjs glycin-gtk4 gnome-autoar gnome-desktop-4 localsearch simde uthash xdg-user-dirs-gtk
  aether cliamp libreoffice-fresh pinta obsidian omacut monologue
  omacalc omawrite hype signed fantasi flowtunes
)
for pkg in "${drop_pkgs[@]}"; do
  pacman -Q "$pkg" >/dev/null 2>&1 && run omarchy pkg drop "$pkg"
done

say 'Shell plugins'
plugin_present() {
  omarchy plugin list --json 2>/dev/null | jq -e --arg id "$1" 'any(.[]; .id == $id)' >/dev/null 2>&1
}
plugins=(
  'typecraft.omacast|https://github.com/typecraft-dev/oma-cast|283fee52e37e20ae9a1dc4920b441e2a873a1bfb'
  'expose.window-overview|https://github.com/kristofferR/omarchy-expose.git|fabd72b7dbdbfcf42fa917f27627f774f950b5bb'
  'io.github.swaits.freespace|https://github.com/swaits/omarchy-freespace.git|9f11e92949167768a45be388c14d12ea17eef928'
  'omaplug|https://github.com/fross100/omaplug.git|f3566678f6f4b4d9911df1ea60588ab22f9f3cc3'
  'jankeesvw.notification-center|https://github.com/jankeesvw/omarchy-notification-center.git|04f604ec3e718c01042735a1052c326b7186edf4'
)
for entry in "${plugins[@]}"; do
  IFS='|' read -r id url commit <<<"$entry"
  if ! plugin_present "$id"; then
    run omarchy plugin add "$url" --enable --yes
  fi
  run omarchy plugin enable "$id"
  if (( PIN_PLUGINS )) && ! (( DRY_RUN )); then
    dir="$HOME/.config/omarchy/plugins/$id"
    if [[ -d "$dir/.git" ]]; then
      git -C "$dir" checkout -q "$commit" || echo "Warning: could not pin $id to $commit" >&2
    fi
  fi
done

dock="$HOME/.config/omarchy/plugins/gabriel.dock"
if [[ ! -e "$dock" ]]; then
  run omarchy plugin clone omarchy.dock
fi
if (( DRY_RUN )); then
  printf '[dry-run] copy %s -> %s\n' "$ROOT/plugins/gabriel.dock/." "$dock"
else
  mkdir -p "$dock"
  cp -a "$ROOT/plugins/gabriel.dock/." "$dock/"
fi
if [[ "$ENABLE_CUSTOM_DOCK" == 1 ]]; then
  run omarchy plugin enable gabriel.dock
else
  run omarchy plugin disable gabriel.dock
fi
run omarchy plugin enable omarchy.dock

say 'Config files'
copy_file "$ROOT/config/omarchy/shell.json" "$HOME/.config/omarchy/shell.json"
copy_file "$ROOT/config/omarchy/shell.toml" "$HOME/.config/omarchy/shell.toml"
copy_file "$ROOT/config/omarchy/defaults/agent" "$HOME/.config/omarchy/defaults/agent"
copy_file "$ROOT/config/omarchy/hooks/theme-set.d/10-owe-sync" "$HOME/.config/omarchy/hooks/theme-set.d/10-owe-sync"
copy_file "$ROOT/config/hypr/bindings.lua" "$HOME/.config/hypr/bindings.lua"
copy_file "$ROOT/config/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
copy_file "$ROOT/config/hypr/omacast.lua" "$HOME/.config/hypr/omacast.lua"

say 'Web app launchers'
for src in "$ROOT"/config/applications/*.desktop; do
  copy_file "$src" "$HOME/.local/share/applications/$(basename "$src")"
done

say 'Dev tooling'
if command -v mise >/dev/null 2>&1; then
  run mise use -g node@26.13.1
else
  echo 'mise not found; run: omarchy install dev-env node && mise use -g node@26.13.1' >&2
fi

if gws --version 2>/dev/null | grep -q '0.22.5'; then
  echo 'gws 0.22.5 already installed'
else
  if (( DRY_RUN )); then
    echo '[dry-run] download, verify, and install gws 0.22.5 to ~/.local/bin/gws'
  else
    tmp="$(mktemp -d /tmp/opencode/gws-install.XXXXXX)"
    trap 'rm -rf "$tmp"' EXIT
    asset=google-workspace-cli-x86_64-unknown-linux-gnu.tar.gz
    base=https://github.com/googleworkspace/cli/releases/download/v0.22.5
    (cd "$tmp" && curl -fsSLO "$base/$asset" && curl -fsSLO "$base/$asset.sha256" && sha256sum -c "$asset.sha256")
    tar -xzf "$tmp/$asset" -C "$tmp"
    install -m 755 "$tmp/gws" "$HOME/.local/bin/gws"
    rm -rf "$tmp"
    trap - EXIT
  fi
fi

say 'Done'
cat <<'EOF'
Manual steps still waiting for you:
  - sudo tailscale up
  - install Artcraft packages from locally downloaded .pkg.tar.zst files
  - sign in to Chrome / Brave Origin / Ladybird
  - gws auth setup (needs gcloud) or gws auth login
  - omarchy restart shell (or log out/in) to load the bar and keybinding changes
EOF
