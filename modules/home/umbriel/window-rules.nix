# Window and layer rules (floating dialogs, REAPER/LSP, Noctalia blur).
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.umbriel;
in
{
  config = lib.mkIf cfg.enable {
    programs.umbriel.settings = {
      window_rule = [
        { blur = true; }
        {
          match.app_id = "^dev.noctalia.Noctalia$";
          default_floating = true;
          default_floating_size_px = {
            width = 1020;
            height = 900;
          };
        }
        {
          match.title = "^Open File$";
          default_floating = true;
        }
        {
          match.title = "^Save As$";
          default_floating = true;
        }
        {
          match.title = "^Confirm$";
          default_floating = true;
        }
        {
          match.title = "^Warning$";
          default_floating = true;
        }
        {
          match.title = "^Error$";
          default_floating = true;
        }
        {
          match.app_id = "^REAPER$";
          match.title = "^REAPER v";
          default_floating = false;
        }
        {
          match.app_id = "^REAPER$";
          match.title = "REAPER Query";
          default_floating = true;
        }
        {
          match.app_id = "^REAPER$";
          match.title = ".*Add FX.*";
          default_floating = true;
        }
        {
          match.app_id = "^lsp-plugins$";
          default_floating = true;
        }
        {
          match.title = ".*LSP.*";
          default_floating = true;
        }
      ];

      layer_rule = [
        {
          match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
          blur = true;
          blur_ignore_alpha = 0.5;
          blur_popups = true;
        }
        {
          match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
          blur_optimized = false;
        }
      ];
    };
  };
}
