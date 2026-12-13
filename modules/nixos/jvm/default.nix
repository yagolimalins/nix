#
# jvm.nix — System JDK (pairs with HM mine.packages.jvm)
#
# programs.java sets JAVA_HOME and puts the JDK on PATH system-wide.
# Maven and other user tooling stay in the Home Manager jvm package group.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.jvm;
in
{
  options.${namespace}.jvm.enable = lib.mkEnableOption "system JDK (programs.java)";

  config = lib.mkIf cfg.enable {
    programs.java = {
      enable = true;
      package = pkgs.jdk25;
    };
  };
}
