# Shared Home Manager toggles (wired via homes.modules).
# Literal `mine` required — `${namespace}` hits an HM freeformType cycle here.
{ lib, ... }:

let
  # Same software set for every user. Group names: lib.mine.packageGroups.
  packageToggles = {
    # system + desktop
    nix = true;
    monitoring = true;
    wayland = true;
    clipboard = true;
    viewers = true;
    fonts = true;

    # dev
    editors = true;
    ides = true;
    cli = true;
    c = false;
    python = false;
    ai = true;
    vcs = true;
    js = true;
    jvm = false;
    rust = true;
    dioxus = false;
    tauri = false;
    gtk = true;
    dotnet = false;
    go = false;
    flutter = false;

    # apps
    databases = true;
    api = true;
    office = false;
    notes = false;
    learning = false;
    browsers = true;
    proton = true;
    mail = true;
    communication = true;

    # media
    media = true;
    creator = true;
    audio = true;
  };
in
{
  home.stateVersion = "26.11";

  mine = lib.mkMerge [
    (lib.mine.enable-modules [
      "xdg"
      "umbriel"
      "noctalia"
      "kitty"
      "shell"
      "nh"
      "thunar"
      "theme"
      "helix"
      "neovim"
      "librewolf"
      "zen"
      "packages"
      "artcraft"
      "input-remapper"
      "input-method"
    ])
    {
      usbAudio.enable = true;
      packages = lib.recursiveUpdate {
        enable = true;
      } (lib.mine.packageGroupsFromToggles packageToggles);
    }
  ];
}
