# Agent instructions

Personal NixOS flake on Snowfall Lib with Home Manager. Namespace `mine`, NixOS 26.11,
hosts `thinkpad` / `laptop` / `desktop`. One rebuild applies system and user config together.

Read the **Layout** and **Conventions** sections of [README.md](README.md) first — they are the
structural reference and are kept current. This file covers only what is easy to get wrong.

## Hard invariants

- Do not rename `mine.*` options, module directory names, package group names, or host names.
  Directory name = option name = flake attribute; renaming one breaks the others.
- Do not touch `flake.lock` or `inputs` unless explicitly asked.
- A refactor adds and removes nothing. Behavior-preserving only.
- Keep the diff minimal. `nix fmt` formats the whole tree, so if it reformats files outside your
  task that is pre-existing drift — leave it out of an unrelated change.
- `git add` new files. Flakes ignore untracked paths, so a new module is invisible to
  `nix flake check` until it is staged. This is why [install.sh](install.sh) stages what it scaffolds.
- Preserve comments that document a real constraint (upstream bugs, link flags, schema paths,
  ordering requirements). Find them with:

```bash
rg -n -g '*.nix' '#3756|1732114|WebKitGTK|lxdo|loaders\.cache|thunar\.xml|hiPrio|freeformType|lockstep'
```

## Where code goes

Helpers under `lib/` are merged into `lib.mine.*` by [lib/default.nix](lib/default.nix).
Put a new helper in the file matching its concern and add the `import` to the `parts`
list there.

| Concern | File |
| --- | --- |
| Module enable batching (`enable-modules`, `modulesFromToggles`) | [lib/modules.nix](lib/modules.nix) |
| Package group names, `packageGroupOn` | [lib/packages.nix](lib/packages.nix) |
| Terminal / Thunar / Yazi launch commands | [lib/apps.nix](lib/apps.nix) |
| Palette and hex converters | [lib/theme.nix](lib/theme.nix) |
| Monitor layout (Umbriel outputs) | [lib/host.nix](lib/host.nix) |
| USB audio switch script | [lib/audio.nix](lib/audio.nix) |
| Binary cache substituters/keys | [lib/caches.nix](lib/caches.nix) |

Everything else:

- **New NixOS module** — `modules/nixos/<name>/` (flat; folder = `mine.<name>`), then add a
  `true`/`false` entry in the `moduleToggles` map in [systems/common.nix](systems/common.nix)
  (`modulesFromToggles`). Prefer `false` over deleting a key when disabling.
- **New HM module** — `modules/home/<name>/`, then add the name to `enable-modules` in
  [homes/common.nix](homes/common.nix).
- **New package in an existing group** — `modules/home/packages/groups/<group>.nix`
  (or under `groups/dev/` for language buckets; orchestrator is `dev.nix`, never nested
  `default.nix` under `groups/`).
- **New package group** — add the name and description to `packageGroups` in
  [lib/packages.nix](lib/packages.nix), then add an explicit `true`/`false` entry in
  [homes/common.nix](homes/common.nix) (`packageGroupsFromToggles` requires an exact match).
- **Custom derivation** — top-level `packages/`. This is a flake output and is unrelated to
  `mine.packages`, which is the Home Manager user package groups.
- **NixOS ↔ HM companions** — system env that pairs with a package group (`jvm`, `dotnet`,
  `artcraft`) needs both toggles. Do not fold NixOS companions under a fictional
  `modules/nixos/dev/` tree.

## Module skeleton

```nix
{ config, lib, namespace, ... }:
let
  cfg = config.${namespace}.<name>;
in
{
  options.${namespace}.<name>.enable = lib.mkEnableOption "…";

  config = lib.mkIf cfg.enable { … };
}
```

Gate package groups with the shared helper, partially applied — never hand-rolled:

```nix
on = lib.${namespace}.packageGroupOn config.${namespace}.packages;   # then: on "rust"
```

Split a large module with the orchestrator pattern used by
[modules/home/theme/default.nix](modules/home/theme/default.nix): `default.nix` holds `imports`
plus the options declaration, and each submodule owns one concern and repeats the same gate.

When to split: ~150–200+ lines **or** ≥2 clear concerns (e.g. Helix languages vs keybinds).
Do **not** create a new `mine.<sub>` option only to split a file — keep the parent
`mine.<name>.enable` (or the existing package-group gate) and repeat that gate in each
submodule. Same rule for `packages/groups/dev/`: language files still use `on "rust"`,
`on "go"`, etc.; group names in [lib/packages.nix](lib/packages.nix) stay unchanged.
Preserve footgun comments; `git add` new files before any flake eval.

## Verifying a change

Do **not** run `nh os switch`, `nixos-rebuild`, `nix fmt`, or `nix flake check` unless the user
explicitly asks in the current turn. The user rebuilds, switches, formats, and checks locally.

When the user does ask for a switch:

```bash
nh os switch
```

When you want a full build without switching (e.g. to compare closures after a refactor):

```bash
for h in thinkpad laptop desktop; do
  nix build --no-link --print-out-paths ".#nixosConfigurations.$h.config.system.build.toplevel"
done
```

**The toplevel store hash changes on every edit, including whitespace and comments.** `self` is
pinned into `nix.registry` and `nixos-version`, so the repo tree is part of the system closure.
Comparing toplevel paths therefore proves nothing.

To prove a refactor is a no-op, compare the closure *with hashes* while filtering the
self-referential paths — `source`, `etc`, `etc-nix-registry.json`, `nixos-version`,
`nixos-system-*`, `system-path`, `system-units`, `user-units`, `dbus-1`, `unit-*.service`,
`X-Restart-Triggers-*`:

```bash
nix-store -qR <toplevel> | grep -vE -- '-(source|etc|nixos-version|system-path)$' | sort
```

Every Home Manager dotfile is its own content-addressed `hm_*` path in that closure, so any
change to a generated config file shows up immediately.

## Known footguns

Documented so they are not "fixed" blindly — each is deliberate or out of scope.

- [modules/home/packages/default.nix](modules/home/packages/default.nix) builds its options with
  `//`, so a package group named `enable` would silently clobber the orchestrator toggle
  ([lib/packages.nix](lib/packages.nix) rejects that name).
- Snowfall loads every `modules/home/**/default.nix`. Under `packages/groups/`, use
  a non-default entry (see `groups/dev/dev.nix`) — never nested `default.nix`
  (checked in [checks/invariants](checks/invariants/default.nix)).
- Reordering `home.packages` changes the `home-manager-path` derivation hash without changing its
  contents, because `buildEnv` takes `paths` in order.
- `modules/home/cli/` is the one module with no `options` block; the `cli` package group gates it.
- NixOS `mine.artcraft` (Flatpak daemon) and HM `mine.artcraft` (suite install) are both
  enabled in `*/common.nix`. Enabling only the HM side without the NixOS toggle leaves
  Flatpak unavailable.
- NixOS `mine.jvm` / `mine.dotnet` pair with HM package groups `jvm` / `dotnet` the same
  way: system JDK / `DOTNET_ROOT`+nix-ld libs on NixOS, Maven/SDK on HM. Toggle both sides
  together. NixOS `mine.ollama` is independent of HM `ai` (CLI agents only).
