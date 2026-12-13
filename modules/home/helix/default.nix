#
# helix — Tokyo Night Storm + ABNT2 navigation (JKLÇ)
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
    lib.mkEnableOption "Helix (ABNT2 keymap + Tokyo Night Storm when mine.theme is on)";
}
