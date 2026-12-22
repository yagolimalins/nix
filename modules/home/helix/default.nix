#
# helix — WhiteSur dark + ABNT2 navigation (JKLÇ)
#
# Submodules: languages (LSP/DAP), keybinds (ABNT2), settings (editor/theme).
#
{ lib, namespace, ... }:

{
  imports = [
    ./languages.nix
    ./keybinds.nix
    ./settings.nix
  ];

  options.${namespace}.helix.enable =
    lib.mkEnableOption "Helix (ABNT2 keymap + WhiteSur dark when mine.theme is on)";
}
