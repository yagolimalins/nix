# ❄ NixOS Multi-Host Configuration

Personal [NixOS](https://nixos.org) flake with [Home Manager](https://github.com/nix-community/home-manager) on [Snowfall Lib](https://snowfall.org). NixOS 26.11, Umbriel + Noctalia, Tokyo Night Storm app theme. Namespace: `mine`.

One rebuild applies system and user config together — no separate `home-manager switch`.

## Quick start

```bash
nh os switch              # default host (see programs.nh.flake)
nh os switch -H thinkpad  # explicit host
```

Flake attribute = directory name under `systems/x86_64-linux/` (e.g. `thinkpad` → `.#thinkpad`).

Alternative:

```bash
sudo nixos-rebuild switch --flake ~/.nix#thinkpad
```

Toggle NixOS stacks in `systems/common.nix` (`moduleToggles`) and user packages in
`homes/common.nix` (`packageToggles`). Group names: `lib/packages.nix`. Format with `nix fmt`.

## Screenshots

![Desktop](screenshots/desktop.png)
![btop](screenshots/btop.png)
![Spotify](screenshots/spotify.png)

## Fresh install

From a minimal NixOS system, run `./install.sh` at the repo root. It:

1. Generates `systems/<arch>/<host>/hardware-configuration.nix` (strips Docker/Podman overlay mounts if present)
2. Scaffolds host and user dirs if missing — never overwrites an existing host `default.nix`
3. Enables flakes + Noctalia/Umbriel Cachix in `~/.config/nix/nix.conf`
4. Creates Lanzaboote Secure Boot keys when appropriate
5. Runs `nixos-rebuild switch --flake .#<host>` (use `nh os switch` afterwards)

Shared software lives in `systems/common.nix` (`moduleToggles`) and `homes/common.nix`
(`packageToggles`) — the installer does not rewrite those. Requires a git repository; the
script `git add`s new files because flakes ignore untracked paths.

BIOS or no ESP at `/boot` → scaffolds GRUB. VMs default to `secureBoot = false`.

Secure Boot on bare metal: firmware Setup Mode → `sudo sbctl enroll-keys -m` → enable Secure Boot in firmware. Skip with `mine.boot.secureBoot = false` in the host config.

## Recipes

New host — run `./install.sh` or copy `systems/x86_64-linux/<host>/`. Shared NixOS modules are enabled in `systems/common.nix`.

Dual monitor (ultrawide + laptop panel, used on thinkpad/laptop):

```nix
imports = [
  ./hardware-configuration.nix
  (lib.${namespace}.dualMonitorHostModule "HDMI-A-1")
];
```

Prefer EDID when the connector name changes across docks (thinkpad):

```nix
(lib.${namespace}.dualMonitorHostModuleDesc "LG Electronics LG HDR WFHD 0x0001372E")
```

New user — create `homes/x86_64-linux/<username>/` (directory name must match the Unix user):

```nix
{ ... }: { }
```

Shared Home Manager modules and package groups come from `homes/common.nix`.

New module — add `modules/nixos/<name>/` or `modules/home/<name>/` with `options.mine.<name>.enable`, then enable in `systems/common.nix` or `homes/common.nix`. Folder name = option name.

## Layout

```
flake.nix                          inputs + Snowfall wiring
install.sh                         bootstrap new hosts
checks/                            flake checks (invariants)
lib/                               lib.mine.* helpers (collision-checked merge)
  modules.nix                      enable-modules + modulesFromToggles
  packages.nix                     package group names + gating
  apps.nix                         Thunar / Yazi folder-open commands
  theme.nix                        Tokyo Night Storm palette + hex converters
  host.nix                         dual-monitor Umbriel outputs
  audio.nix                        USB audio switch script
  caches.nix                       Noctalia/Umbriel substituters + keys
systems/common.nix                 shared NixOS mine.* toggles
systems/x86_64-linux/<host>/       hostname, hardware, mine.host facts
homes/common.nix                   shared HM mine.* toggles + package groups
homes/x86_64-linux/<user>/         per-user overrides (wallpaper, …)
modules/nixos|home/<name>/         → mine.<name>.enable (orchestrator when large)
modules/home/cli/                  tools.nix, broot.nix, zellij.nix, yazi.nix
modules/home/packages/groups/      packages per group
modules/home/packages/groups/dev/  language buckets + dev.nix (not default.nix)
modules/home/theme/                orchestrator example (imports + enable)
modules/home/helix/                languages / keybinds / settings
modules/home/zen/                  icons / search / settings / desktop-entry
modules/home/noctalia/             shell / bar / lockscreen / plugins
modules/home/umbriel/              binds / window-rules (+ outputs in default)
modules/nixos/audio/               realtime / pipewire / wireplumber
packages/                          custom derivations (≠ mine.packages)
```


Hosts: `thinkpad`, `laptop`, `desktop`.

## Conventions

- Opt-in modules via `mine.<name>.enable`: NixOS uses `lib.mine.modulesFromToggles` in
  `systems/common.nix` (bool map; `false` keeps stacks easy to re-enable); HM still batches
  with `lib.mine.enable-modules` in `homes/common.nix`
- Host facts on `mine.host.*` — shared modules read `osConfig`, not `if host ==`
- `homes/common.nix` uses literal `mine`, not `${namespace}` (Home Manager freeformType cycle)
- `packages/` = custom flake derivations; `mine.packages` = Home Manager user package groups
- `modules/home/cli/` is the one module with no `mine.<name>.enable` — the `cli` package group gates it
- **Orchestrator pattern** — if a module grows past ~150–200 lines or has ≥2 clear concerns, split like `theme/`: `default.nix` holds `imports` + `options.*.enable`; each submodule repeats the same `mkIf` gate. Do **not** invent a new `mine.<sub>` option just to split a file.
- `git add` new files (flakes ignore untracked paths); avoid tree-wide `nix fmt` churn in unrelated PRs
- stateVersion `26.11` · format with `nix fmt` (treefmt + nixfmt)
