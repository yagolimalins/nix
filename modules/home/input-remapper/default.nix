#
# input-remapper — Declarative presets + session login autoload
#
# Presets are store symlinks (GUI can't save). Rebuild reload:
# NixOS mine.input-remapper ExecStartPost (runuser). Avoid HM oneshots —
# activation waits on them while the system daemon restarts.
#
# config.json must declare version == pkgs.input-remapper.version: autoload
# runs migrations that rewrite config.json, and HM store symlinks are
# read-only (OSError Errno 30 → presets never inject).
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.input-remapper;
  origin = "16449b01c96d206924e4566166d681f8";

  # Dongles that carry the Redragon Fizz Pro (2.4G + BT).
  devices = [
    "Compx 2.4G Wireless Receiver"
    "CX 2.4G Wireless Receiver"
    "BT5.0 KB Keyboard"
  ];

  mkMap = codes: symbol: {
    input_combination = builtins.map (code: {
      type = 1;
      inherit code;
      origin_hash = origin;
    }) codes;
    target_uinput = "keyboard";
    output_symbol = symbol;
    mapping_type = "key_macro";
  };

  redragonPreset = [
    (mkMap [ 97 17 ] "Up")
    (mkMap [ 97 30 ] "Left")
    (mkMap [ 97 31 ] "Down")
    (mkMap [ 97 32 ] "Right")
    (mkMap [ 97 1 ] "apostrophe")
    (mkMap [ 97 42 1 ] "Shift_L + apostrophe")
    (mkMap [ 54 42 1 ] "Shift_L + apostrophe")
    (mkMap [ 54 1 ] "apostrophe")
    (mkMap [ 54 17 ] "Up")
    (mkMap [ 54 30 ] "Left")
    (mkMap [ 54 31 ] "Down")
    (mkMap [ 54 32 ] "Right")
  ];

  presetFile = {
    force = true;
    text = builtins.toJSON redragonPreset;
  };
in
{
  options.${namespace}.input-remapper.enable =
    lib.mkEnableOption "declarative input-remapper presets";

  config = lib.mkIf cfg.enable {
    ${namespace}.umbriel.extraAutostart = [
      "input-remapper-control --command autoload"
    ];

    xdg.configFile = {
      "input-remapper-2/config.json" = {
        force = true;
        text = builtins.toJSON {
          version = pkgs.input-remapper.version;
          autoload = lib.genAttrs devices (_: "Redragon Fizz Pro");
        };
      };
    }
    // lib.listToAttrs (
      map (device: {
        name = "input-remapper-2/presets/${device}/Redragon Fizz Pro.json";
        value = presetFile;
      }) devices
    );
  };
}
