# omarchy_personal

My Omarchy setup as a recipe: the packages I added, the ones I removed, the shell plugins I installed, and the exact user-level config that makes the desktop feel like mine.

This is a **personal snapshot**, not an official Omarchy package. It was captured from this machine on 2026-11-28 from `/var/log/pacman.log`, shell history, agent prompt history, and the live config under `~/.config/`.

## What is in here

| Path | Purpose |
| --- | --- |
| `RECIPE.md` | The human-readable recipe for a fresh Omarchy install, in the order I'd do it. |
| `install.sh` | The automated version of that recipe. Run on a fresh Omarchy install; supports `--dry-run`. |
| `manifests/` | What was added and removed, plugin URLs + pinned commits, CLI tooling, and the raw pacman transactions. |
| `config/` | Exact copies of my user config: shell/bar layout, keybindings, defaults, hooks, and web app launchers. |
| `plugins/gabriel.dock/` | My clone of the stock dock plugin. Kept in the repo but **disabled** — I re-enabled `omarchy.dock`. |
| `scripts/verify.sh` | Sanity-check that a machine matches this recipe. |
| `scripts/snapshot.sh` | Refresh the captured config/transactions from the current machine. |

## Taste summary

- **Agent-first**: OpenCode is the default agent; `SUPER+A` launches the agent CLI. Omacast replaces the launcher on `SUPER+SPACE`, and the Omarchy menu moves to `ALT+SPACE`.
- **Minimal preinstalls**: removed the Omarchy app bundle (`omacut`, `monologue`, `omacalc`, `omawrite`, `hype`, `signed`, `fantasi`, `flowtunes`, `obsidian`, `libreoffice`, `pinta`, `aether`, `cliamp`, …) plus `obs-studio`, `xournalpp`, and the GNOME/nautilus/evince/imv leftovers. Kept Folio, Omaview, Papers, and Freebuff.
- **Browser-heavy**: Chrome is default, with Brave Origin and Ladybird installed alongside. Google web apps (Gmail, Contacts, Maps, Messages, Photos) and X have dedicated launchers.
- **Multilingual input**: fcitx5 with chewing, hangul, mozc, and Chinese addons.
- **Bar with a world view**: five city clocks (Buenos Aires, London, Dubai, Tokyo, Los Angeles), weather, update indicator, and the Free Space / Notification Center / Omaplug / Exposé / Omacast plugins. Tailscale widget is enabled; lock after 5 minutes, screensaver after 2.5.
- **Developer machine**: Podman, Node 26 via mise, OpenCode (+ desktop), Antigravity (+ CLI), Playwright CLI, uv, pi, GitHub CLI (`gh`), Forgejo CLI (`fj`) for the personal server in pik8s, and the `gws` Google Workspace CLI in `~/.local/bin`. Git commits use Gabriel Benselum &lt;gbenselum@gmail.com&gt;.
- **Local AI and extras**: Omarchy local AI, Owe with a theme-sync hook, Artcraft's Craft suite, Tailscale, fwupd, and a pile of small utilities (`omasnap`, `disktree`, `gliff`, `vi`, …).

## Using it

On a fresh Omarchy install:

```bash
git clone <this-repo> ~/Work/omarchy_personal
cd ~/Work/omarchy_personal
./install.sh --dry-run   # see the plan
./install.sh             # apply it
./scripts/verify.sh      # check the result
```

`install.sh` backs up any config file it replaces to `~/.config/omarchy_personal-backups/<timestamp>/`. The GitHub remote is `origin`; the same repo is also mirrored to the personal Forgejo instance as `forgejo` (<http://pik8s.chamois-bonito.ts.net:30080/gabriel/omarchy_personal>). `scripts/git-credential-forgejo` lets git push reuse the token that `fj` stores locally — no token is kept here.

Some steps stay manual by design: signing into browsers, `sudo tailscale up`, Google OAuth for `gws`, installing the Artcraft packages from their downloaded `.pkg.tar.zst` files, and any fingerprint/dictation setup prompts. `RECIPE.md` lists them.

## Notes on provenance

- The Artcraft packages (`ai.storyteller.*`) came from locally downloaded installers, not a public repo; they are in the manifest but cannot be auto-installed from here.
- Your cloned dock (`gabriel.dock`, from `omarchy.dock`) is stored as source. It is currently disabled in favour of the stock dock — set `ENABLE_CUSTOM_DOCK=1` when running `install.sh` if you want to flip that.
- Plugin commits are pinned so a future install gets the same versions; set `PIN_PLUGINS=0` to track each plugin's default branch instead.
