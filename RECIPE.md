# The recipe

How to rebuild this desktop on a fresh Omarchy install. Phases 1–7 are automated by `./install.sh`; the manual steps at the end need you.

## 0. Base system

Install Omarchy normally, update it once, and log in:

```bash
omarchy update
```

Keep the machine's real hostname/user; the config in this repo is user-level (`~`), so it follows your account.

## 1. Defaults and look

```bash
omarchy default browser chrome
omarchy default terminal foot
omarchy default editor nvim
omarchy default agent opencode
omarchy theme set ethereal
```

Font base size is 12 (`~/.config/omarchy/shell.toml`).

Git identity:

```bash
git config --global user.name "Gabriel Benselum"
git config --global user.email "gbenselum@gmail.com"
```

## 2. Packages I added

Installed via `omarchy pkg add` (Arch/Omarchy repos):

- Graphics/firmware: `vulkan-radeon`, `fwupd`
- System/services: `omasnap`, `owe`, `owe-lockfeed`, `vi`, `disktree-bin`, `gliff`, `xorg-xsetroot`, `xorg-xrandr`, `qtengine`, `rtkit`, `kmscon`, `podman`, `crun`, `tailscale`, `cmake`
- Omarchy extras: `omarchy-hyprland-titlebars`, `omarchy-power-profiles-daemon`, `omarchy-screensaver`, `omarchy-local-ai`, `omarchy-themes-loops`
- Input methods: `fcitx5-mozc`, `fcitx5-hangul`, `fcitx5-chinese-addons`, `fcitx5-chewing`
- Browsers: `google-chrome`, `brave-origin-bin`, `ladybird-bin`
- Agents/dev: `opencode`, `opencode-desktop`, `antigravity`, `antigravity-cli`, `pi-coding-agent`, `playwright-cli`, `uv`, `github-cli` (installed via `omarchy-pkg-add-curated`), `forgejo-cli` (binary `fj`, for the Forgejo server in pik8s)
- Apps: `folio`, `omaview`, `papers`, `ghostscript`, `xdg-user-dirs`, `freebuff`

`papers`, `ghostscript`, and `xdg-user-dirs` were marked explicit after the default app swap (evince/nautilus → Papers/Folio). The Artcraft launchers (`ai.storyteller.artcraft-launcher`, `wordcraft`, `photocraft`, `deckcraft`, `gridcraft`) were installed from local `.pkg.tar.zst` files — see manual steps.

Node 26.13.1 is installed with mise; `gws` 0.22.5 lives in `~/.local/bin/gws`.

## 3. Packages I removed

```bash
omarchy pkg drop tensaku dua-cli openai-codex obs-studio xournalpp
omarchy pkg drop evince sushi nautilus-python nautilus yaru-icon-theme imv mpv-mpris
omarchy pkg drop gjs glycin-gtk4 gnome-autoar gnome-desktop-4 localsearch simde uthash xdg-user-dirs-gtk
omarchy pkg drop aether cliamp libreoffice-fresh pinta obsidian omacut monologue \
  omacalc omawrite hype signed fantasi flowtunes
```

That last line is the Omarchy preinstall bundle I trimmed. The GNOME and multimedia leftovers went with it. See `manifests/packages-removed.txt` for the full list, including transitive dependencies that pacman removed automatically.

## 4. Shell plugins

Install and enable these in order:

```bash
omarchy plugin add https://github.com/typecraft-dev/oma-cast --enable --yes            # typecraft.omacast
omarchy plugin add https://github.com/kristofferR/omarchy-expose.git --enable --yes    # expose.window-overview
omarchy plugin add https://github.com/swaits/omarchy-freespace.git --enable --yes      # io.github.swaits.freespace
omarchy plugin add https://github.com/fross100/omaplug.git --enable --yes              # omaplug
omarchy plugin add https://github.com/jankeesvw/omarchy-notification-center.git --enable --yes
omarchy plugin enable jankeesvw.notification-center
```

Each is pinned to the commit in `manifests/plugins.toml`. My cloned dock is kept in `plugins/gabriel.dock/` but disabled; the stock `omarchy.dock` is enabled:

```bash
omarchy plugin clone omarchy.dock         # only if gabriel.dock does not exist
omarchy plugin disable gabriel.dock
omarchy plugin enable omarchy.dock
```

## 5. Config files

Copy the files in `config/` to the matching paths in `$HOME`:

| From repo | To |
| --- | --- |
| `config/omarchy/shell.json` | `~/.config/omarchy/shell.json` |
| `config/omarchy/shell.toml` | `~/.config/omarchy/shell.toml` |
| `config/omarchy/defaults/agent` | `~/.config/omarchy/defaults/agent` |
| `config/omarchy/hooks/theme-set.d/10-owe-sync` | `~/.config/omarchy/hooks/theme-set.d/10-owe-sync` |
| `config/hypr/bindings.lua` | `~/.config/hypr/bindings.lua` |
| `config/hypr/hyprland.lua` | `~/.config/hypr/hyprland.lua` |
| `config/hypr/omacast.lua` | `~/.config/hypr/omacast.lua` |
| `config/applications/*.desktop` | `~/.local/share/applications/` |

Then apply:

```bash
omarchy theme refresh
omarchy restart shell
```

The keybinding changes are: `SUPER+A` → default agent CLI, `SUPER+SPACE` → omacast, `ALT+SPACE` → Omarchy menu. The shell layout also pins the Antigravity tray icon, sets five world clocks, and shortens idle timers.

## 6. Web apps

The launchers in `config/applications/` are exact copies: Gmail, Google Contacts, Google Maps, Google Messages, Google Photos, and X. Copying them is enough. If you prefer Omarchy's own command:

```bash
omarchy webapp install Gmail https://mail.google.com gmail
omarchy webapp install "Google Contacts" https://contacts.google.com/ google-contacts
omarchy webapp install "Google Maps" https://maps.google.com google-maps
omarchy webapp install "Google Messages" https://messages.google.com/web/conversations google-messages
omarchy webapp install "Google Photos" https://photos.google.com/ google-photos
omarchy webapp install X https://x.com/ x
```

## 7. Dev tooling

```bash
omarchy install dev-env node           # mise
mise use -g node@26.13.1
omarchy-pkg-add-curated github-cli     # gh; curated so no password in the local session
omarchy pkg add forgejo-cli            # fj; Forgejo CLI for the pik8s server

# gws: verify the checksum before installing
asset=google-workspace-cli-x86_64-unknown-linux-gnu.tar.gz
base=https://github.com/googleworkspace/cli/releases/download/v0.22.5
curl -fsSLO "$base/$asset" && curl -fsSLO "$base/$asset.sha256"
sha256sum -c "$asset.sha256"
tar -xzf "$asset" && install -m 755 gws ~/.local/bin/gws
```

## Manual steps (script will not do these)

1. `sudo tailscale up` and sign in — the Tailscale widget only appears once the service is up.
2. Install the Artcraft packages from the files downloaded in `~/Downloads` / `~/.cache/artcraft-launcher/downloads` via the Artcraft launcher.
3. Sign in to Chrome, Brave Origin, and Ladybird; approve Google web apps in the browser profile.
4. `gws auth setup` (needs `gcloud`) or place `~/.config/gws/client_secret.json` and run `gws auth login`.
5. Authenticate `fj` against the pik8s Forgejo instance at `http://pik8s.chamois-bonito.ts.net:30080`. Forgejo 10.0.3 does not support `fj`'s browser login, so create an application token at `http://pik8s.chamois-bonito.ts.net:30080/user/settings/applications`, then run:
   ```bash
   fj auth add-token -H http://pik8s.chamois-bonito.ts.net:30080
   ```
   (It prompts for the token; no token is stored in this repo.)
6. Fingerprint and dictation invites appear through Omarchy's post-update hooks; set them up if you want them.
7. Log out and back in so the shell/bar plugin changes fully load.

## 8. Forgejo mirror on pik8s

`origin` stays GitHub. Add the same repo on the personal Forgejo instance as a second remote named `forgejo`:

```bash
fj auth add-token -H http://pik8s.chamois-bonito.ts.net:30080
fj repo create omarchy_personal -H http://pik8s.chamois-bonito.ts.net:30080 \
  -d "Personal Omarchy setup: installs, removals, plugins, and a reproducible install recipe" \
  -r forgejo -p
```

Forgejo advertises its internal `ROOT_URL` (`forgejo.pik8s.local`) when creating the remote, so point it at the reachable Tailnet address and let git reuse `fj`'s token for pushes:

```bash
git remote set-url forgejo http://pik8s.chamois-bonito.ts.net:30080/gabriel/omarchy_personal.git
install -m 755 scripts/git-credential-forgejo ~/.local/bin/git-credential-forgejo
git config --global "credential.http://pik8s.chamois-bonito.ts.net:30080.helper" \
  "!$HOME/.local/bin/git-credential-forgejo"
git push forgejo master
```

The Forgejo account is `gabriel` (GitHub is `gbenselum`); the helper reads the token from `~/.local/share/forgejo-cli/keys.json`, so no secret lives in this repo.

## Verify

```bash
./scripts/verify.sh
```
