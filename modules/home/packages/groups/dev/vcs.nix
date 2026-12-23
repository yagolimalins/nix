# Package group: vcs.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
  themeCfg = config.${namespace}.theme;
  palette = lib.${namespace}.palette;
  tmTheme = pkgs.writeText "whitesur-read.tmTheme" (lib.${namespace}.mkTmTheme palette);
in
{
  config = lib.mkIf (on "vcs") (
    lib.mkMerge [
      {
        home.packages = with pkgs; [
          git
          gh
          gitui
        ];
      }
      (lib.mkIf themeCfg.enable {
        xdg.configFile."gitui/theme.ron".text = lib.${namespace}.mkGituiTheme palette;
        # gitui loads `{syntax}.tmTheme` from its config dir before syntect defaults.
        xdg.configFile."gitui/whitesur-read.tmTheme".source = tmTheme;
      })
    ]
  );
}
