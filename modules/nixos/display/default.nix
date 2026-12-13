#
# display — Umbriel + noctalia-greeter (greetd, portals, logind)
#
# Pairs with HM mine.umbriel + mine.noctalia. Not the file-manager "desktop" module.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.display;
  palette = lib.${namespace}.palette;
  cursor = lib.${namespace}.cursorTheme;
  strip = lib.removePrefix "#";
in
{
  options.${namespace}.display.enable =
    lib.mkEnableOption "Umbriel display stack (noctalia-greeter, portals, logind)";

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        programs.umbriel.enable = true;

        # Lid policy left to Umbriel events; logind must not suspend on close.
        services.logind.settings.Login = {
          HandleLidSwitch = "ignore";
          HandleLidSwitchDocked = "ignore";
          HandlePowerKey = "suspend";
        };

        # VT palette still Storm for TTY recovery.
        console.colors = map strip [
          palette.bg
          palette.urgent
          palette.ok
          palette.warning
          palette.accent
          palette.purple
          palette.cyan
          palette.text
          palette.muted
          palette.urgent
          palette.ok
          palette.warning
          palette.accent
          palette.purple
          palette.cyan
          palette.text
        ];

        services.displayManager.noctalia-greeter = {
          enable = true;
          settings = {
            session.default = "Umbriel";
            # Match Umbriel host scales (1.0). Without this the greeter
            # auto-scales from EDID DPI and UI/cursor look oversized vs Noctalia.
            output.scale = 1.0;
            appearance = {
              scheme = "Synced";
              theme_mode = "dark";
              font_family = "Inter";
              corner_radius_scale = 0.6;
              hide_logo = true;
              scheme_selector_position = "hidden";
              palette = {
                primary = palette.accent;
                on_primary = palette.onAccent;
                secondary = palette.cyan;
                on_secondary = palette.onAccent;
                tertiary = palette.purple;
                on_tertiary = palette.onAccent;
                error = palette.urgent;
                on_error = palette.onAccent;
                surface = palette.bg;
                on_surface = palette.text;
                surface_variant = palette.surface;
                on_surface_variant = palette.muted;
                outline = palette.border;
                shadow = palette.bg;
                hover = palette.accent;
                on_hover = palette.onAccent;
              };
              wallpaper = {
                fill_color = palette.bg;
                fill_mode = "crop";
              };
            };
            cursor = {
              theme = cursor.name;
              size = cursor.size;
              path = pkgs.bibata-cursors;
            };
            keyboard.layout = "br";
          };
        };

        # Umbriel NixOS module already sets portal defaults; keep gtk for Settings/FileChooser.
        xdg.portal = {
          enable = true;
          extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
          config.umbriel = {
            default = [
              "umbriel"
              "gtk"
            ];
            "org.freedesktop.impl.portal.Settings" = "gtk";
            "org.freedesktop.impl.portal.FileChooser" = "gtk";
          };
        };
      }

      # BGRT stock continuity (Fedora-style): keep the OEM splash frame through
      # Plymouth → greeter. Do not scrub fb0 — black gaps are worse than Lenovo.
      # Quit only after greetd is up, with --retain-splash until the greeter paints.
      (lib.mkIf config.boot.plymouth.enable (
        let
          plymouthBin = lib.getExe' config.boot.plymouth.package "plymouth";
        in
        {
          services.greetd.greeterManagesPlymouth = true;

          systemd.services.plymouth-quit = {
            wantedBy = lib.mkForce [ ];
            serviceConfig.ExecStart = lib.mkForce [ "-${plymouthBin} quit --retain-splash" ];
          };

          systemd.services.greetd = {
            conflicts = [ "plymouth-quit.service" ];
            onFailure = [ "plymouth-quit.service" ];
            serviceConfig.ExecStartPost = [
              "-${pkgs.writeShellScript "greetd-plymouth-handoff" ''
                set -eu
                plymouth=${lib.escapeShellArg plymouthBin}
                "$plymouth" deactivate 2>/dev/null || true
                # Settle so noctalia-greeter can claim DRM; last BGRT frame stays.
                ${pkgs.coreutils}/bin/sleep 2
                "$plymouth" quit --retain-splash 2>/dev/null || true
              ''}"
            ];
          };
        }
      ))
    ]
  );
}
