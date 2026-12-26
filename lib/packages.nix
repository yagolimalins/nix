# Home Manager package group helpers (mine.packages.*).
# Custom flake derivations live in top-level packages/ — not here.
{ lib, ... }:

let
  # Single source of truth for mine.packages.<group>.enable options.
  # packages/default.nix merges options with //; a group named "enable" would
  # clobber the orchestrator toggle — rejected below.
  packageGroupsRaw = {
    nix = "Nix tooling (nixfmt, nixd, nil)";
    monitoring = "system monitors (btop, bottom, fastfetch) + stress (s-tui, stress-ng)";

    wayland = "Wayland session applets and helpers";
    clipboard = "screenshots and clipboard";
    viewers = "light file viewers";
    fonts = "user fonts";

    editors = "lightweight editors (neovim, helix)";
    ides = "heavy IDEs (VS Code, Cursor, Zed)";
    cli = "CLI essentials (fzf, bat, broot, yazi, …)";
    c = "C toolchain (gcc)";
    python = "Python tooling (uv)";
    ai = "AI CLI tools";
    vcs = "version control";
    js = "JavaScript / TypeScript";
    jvm = "JVM tooling";
    rust = "Rust toolchain (stable + wasm32-unknown-unknown + trunk)";
    dioxus = "Dioxus CLI + web/desktop native deps";
    tauri = "Tauri CLI (cargo-tauri) + Linux WebKit/GTK deps";
    gtk = "GTK4/Libadwaita (Relm4, …)";
    dotnet = ".NET SDK";
    go = "Go toolchain + gopls (LSP)";
    flutter = "Flutter stable + Android SDK (device, no emulator)";

    databases = "database GUIs";
    api = "API clients";
    office = "office suite";
    notes = "markdown / notes";
    learning = "flashcards / study";
    browsers = "browsers (Chromium)";
    proton = "Proton suite (VPN, Pass, Mail Bridge)";
    mail = "mail client";
    communication = "communication apps";

    media = "media playback (VLC, Spotify with pinyin lyrics)";
    creator = "recording / editing";
    audio = "audio production (REAPER, Carla, LSP, TONE3000/NAM, MuseScore)";
  };

  packageGroups =
    if packageGroupsRaw ? enable then
      throw "mine.packages: package group name \"enable\" is reserved"
    else
      packageGroupsRaw;

  packageGroupNames = builtins.attrNames packageGroups;
in
{
  inherit packageGroups packageGroupNames;

  # Shared toggles in homes/common.nix: { rust = true; … } → mine.packages.*.enable.
  # Keys must match packageGroupNames exactly (no missing / no extras).
  packageGroupsFromToggles =
    toggles:
    let
      names = builtins.attrNames toggles;
      missing = lib.subtractLists names packageGroupNames;
      extra = lib.subtractLists packageGroupNames names;
    in
    if missing == [ ] && extra == [ ] then
      lib.mapAttrs (_: on: { enable = on; }) toggles
    else
      throw (
        "mine.packages toggles must list every package group exactly once."
        + lib.optionalString (missing != [ ]) " Missing: ${lib.concatStringsSep ", " missing}."
        + lib.optionalString (extra != [ ]) " Unknown: ${lib.concatStringsSep ", " extra}."
      );

  # Gated package group: mine.packages.enable && mine.packages.<group>.enable
  packageGroupOn = pkgCfg: group: pkgCfg.enable && pkgCfg.${group}.enable;
}
