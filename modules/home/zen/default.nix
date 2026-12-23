#
# zen — Home Manager profile (community flake programs.zen-browser)
#
# Submodules: search, settings, desktop-entry. Icons: ./icons.nix (pure).
#
{ lib, namespace, ... }:

{
  imports = [
    ./search.nix
    ./settings.nix
    ./desktop-entry.nix
  ];

  options.${namespace}.zen.enable = lib.mkEnableOption "Zen Browser with compact mode and multiple toolbars";
}
