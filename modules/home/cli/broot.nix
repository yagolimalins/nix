#
# cli/broot — modal file tree that opens files in Helix.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages "cli";
  themeCfg = config.${namespace}.theme;
  palette = lib.${namespace}.palette;
  tmTheme = pkgs.writeText "whitesur-read.tmTheme" (lib.${namespace}.mkTmTheme palette);
  # broot 1.63+ accepts a .tmTheme path; 1.61 only accepts bundled syntect names.
  brootSyntaxTheme =
    if lib.versionAtLeast pkgs.broot.version "1.63.0" then "${tmTheme}" else "OceanDark";
  # Profile hx is the extraPackages wrapper. pkgs.helix has no LSPs on PATH.
  hx = "${config.home.profileDirectory}/bin/hx";
  rgb = lib.${namespace}.hexToRgbFunc;

  brootSkin = {
    default = "${rgb palette.readText} ${rgb palette.bg}";
    tree = "${rgb palette.readMuted} none";
    parent = "${rgb palette.readMuted} none";
    file = "${rgb palette.readText} none";
    directory = "${rgb palette.readGrey} none bold";
    exe = "${rgb palette.readGreen} none";
    link = "${rgb palette.readMagenta} none";
    selected_line = "none ${rgb palette.border}";
    char_match = "${rgb palette.readGreen} none bold";
    file_error = "${rgb palette.readRed} none";
    input = "${rgb palette.readText} ${rgb palette.surface}";
    flag_label = "${rgb palette.readMuted} ${rgb palette.surface}";
    flag_value = "${rgb palette.readCyan} ${rgb palette.surface}";
    status_normal = "${rgb palette.readMuted} ${rgb palette.surface}";
    status_error = "${rgb palette.readText} ${rgb palette.readRed}";
    status_italic = "${rgb palette.readCyan} ${rgb palette.surface}";
    status_bold = "${rgb palette.readGrey} ${rgb palette.surface} bold";
    git_status_modified = "${rgb palette.readOrange} none";
    git_status_new = "${rgb palette.readGreen} none bold";
    git_status_conflicted = "${rgb palette.readRed} none";
    mode_command_mark = "${rgb palette.bg} ${rgb palette.readGrey} bold";
    scrollbar_thumb = "${rgb palette.readGrey} none";
    scrollbar_track = "${rgb palette.border} none";
  };
in
{
  config = lib.mkIf on {
    # Modal: j/k/l/ç are verbs (type-to-filter would eat them). Search with / or space.
    programs.broot = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        modal = true;
        initial_mode = "command";
        default_flags = "";
        show_selection_mark = false;
        auto_open_staging_area = false;
        quit_on_last_cancel = false;
        cols_order = [
          "branch"
          "name"
        ];
        verbs = [
          {
            key = "h";
            execution = ":mode_command";
          }
          {
            key = "j";
            execution = ":parent";
          }
          {
            key = "k";
            execution = ":line_down";
          }
          {
            key = "l";
            execution = ":line_up";
          }
          {
            key = "ç";
            apply_to = "directory";
            execution = ":focus";
          }
          {
            key = "enter";
            apply_to = "directory";
            execution = ":focus";
          }
          {
            invocation = "helix";
            key = "enter";
            apply_to = "file";
            external = [
              "${hx}"
              "{file}"
            ];
            leave_broot = false;
            switch_terminal = false;
          }
        ];
      }
      // lib.optionalAttrs themeCfg.enable {
        skin = brootSkin;
        syntax_theme = brootSyntaxTheme;
      };
    };
  };
}
