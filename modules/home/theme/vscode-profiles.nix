# VS Code multi-profile theme (activation script).
#
# Close VS Code before activation — Home Manager merges the default profile
# settings and this script mutates profiles/*/settings.json.
# mutableUserSettings keeps User/settings.json writable so the editor and
# Settings Sync can persist changes; declared theme keys still win on switch.
{
  config,
  lib,
  pkgs,
  inputs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.theme;
  pkgCfg = config.${namespace}.packages;
  on = lib.${namespace}.packageGroupOn pkgCfg;

  vscodeSettings = lib.${namespace}.vscodeThemeSettings;

  # Default profile is HM-managed; this script only touches User/profiles/*.
  applyProfileThemesScript = pkgs.writeShellScript "vscode-apply-profile-themes" ''
    set -euo pipefail
    theme='${builtins.toJSON vscodeSettings}'
    profilesDir="${config.xdg.configHome}/Code/User/profiles"

    apply_theme() {
      local file="$1"
      mkdir -p "$(dirname "$file")"
      if [ -f "$file" ]; then
        ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$file" <(printf '%s' "$theme") > "$file.new"
        mv "$file.new" "$file"
      else
        printf '%s\n' "$theme" > "$file"
      fi
    }

    if [ -d "$profilesDir" ]; then
      for profileDir in "$profilesDir"/*/; do
        [ -d "$profileDir" ] || continue
        apply_theme "''${profileDir}settings.json"
      done
    fi
  '';
in
{
  config = lib.mkIf (cfg.enable && on "ides") {
    programs.vscode = {
      enable = true;
      profiles.default = {
        mutableUserSettings = true;
        userSettings = vscodeSettings;
      };
    };

    home.activation.vscodeProfileThemes =
      inputs.home-manager.lib.hm.dag.entryAfter [ "writeBoundary" ]
        ''
          run ${applyProfileThemesScript}
        '';

    xdg.configFile."Cursor/User/settings.json".text = builtins.toJSON vscodeSettings;
  };
}
