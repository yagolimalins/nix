# Shared NixOS module toggles for every host (wired via systems.modules.nixos).
{ lib, namespace, ... }:

let
  # Flip booleans to opt stacks back in; names match modules/nixos/<name>/.
  moduleToggles = {
    adb = false;
    artcraft = true;
    audio = true;
    bluetooth = true;
    boot = true;
    desktop = true;
    display = true;
    dns = true;
    dotnet = false;
    fonts = true;
    input-method = true;
    input-remapper = true;
    jvm = false;
    locale = true;
    logging = true;
    networking = true;
    nh = true;
    nix = true;
    ollama = false;
    postgresql = false;
    printing = true;
    programs = true;
    sqlserver = false;
    tailscale = true;
    users = true;
    virtualisation = false;
  };
in
{
  ${namespace} = lib.${namespace}.modulesFromToggles moduleToggles;
}
