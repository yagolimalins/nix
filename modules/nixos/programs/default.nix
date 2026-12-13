#
# programs.nix — Login shell + unpatched dynamic linker
#
# Zsh must be registered in /etc/shells for it to be a valid login shell.
# nix-ld lets unpatched dynamic binaries (e.g. .NET tooling) run; library
# lists for specific stacks live in their companion modules (mine.dotnet).
#
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.programs;
in
{
  options.${namespace}.programs.enable = lib.mkEnableOption "nix-ld and Zsh registration";

  config = lib.mkIf cfg.enable {
    programs.zsh.enable = true; # registers zsh in /etc/shells
    programs.nix-ld.enable = true;
  };
}
