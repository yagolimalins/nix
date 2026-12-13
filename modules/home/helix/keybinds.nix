# Helix ABNT2 navigation (JKLÇ).
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.helix;
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;

  # Shift hjkl one key right on ABNT2: j/k/l/ç = ← ↓ ↑ →
  abnt2Dirs =
    {
      left,
      down,
      up,
      right,
    }:
    {
      h = "no_op";
      j = left;
      k = down;
      l = up;
      "ç" = right;
    };

  # Hide arrow keys; view mode also drops default Ctrl-hjkl scroll aliases
  abnt2LegacyArrows = {
    left = "no_op";
    right = "no_op";
    up = "no_op";
    down = "no_op";
  };

  abnt2LegacyView = abnt2LegacyArrows // {
    "C-h" = "no_op";
    "C-j" = "no_op";
    "C-k" = "no_op";
    "C-l" = "no_op";
  };

  abnt2LegacyWindow = abnt2LegacyArrows // {
    "C-h" = "no_op";
    H = "no_op";
    J = "no_op";
    K = "no_op";
    L = "no_op";
  };

  abnt2Vertical =
    {
      down,
      up,
    }:
    {
      h = "no_op";
      j = "no_op"; # default scroll_down, superseded by k
      k = down;
      l = up;
    }
    // abnt2LegacyView;

  # Ctrl + same key as jump: swap instead (reliable on ABNT2 vs Shift)
  abnt2Swap =
    {
      left,
      down,
      up,
      right,
    }:
    {
      H = "no_op";
      J = "no_op";
      K = "no_op";
      L = "no_op";
      "C-j" = left;
      "C-k" = down;
      "C-l" = up;
      "C-ç" = right;
    };

  # Ctrl + JKLÇ — jump split from normal mode (swap stays under Ctrl-w / Space w)
  abnt2GlobalJump =
    {
      left,
      down,
      up,
      right,
    }:
    {
      "C-j" = left;
      "C-k" = down;
      "C-l" = up;
      "C-ç" = right;
    };

  abnt2Move = {
    left = "move_char_left";
    down = "move_line_down";
    up = "move_line_up";
    right = "move_char_right";
  };

  abnt2Extend = {
    left = "extend_char_left";
    down = "extend_line_down";
    up = "extend_line_up";
    right = "extend_char_right";
  };

  windowMode =
    abnt2Dirs {
      left = "jump_view_left";
      down = "jump_view_down";
      up = "jump_view_up";
      right = "jump_view_right";
    }
    // abnt2Swap {
      left = "swap_view_left";
      down = "swap_view_down";
      up = "swap_view_up";
      right = "swap_view_right";
    }
    // abnt2LegacyWindow;

  viewMode = abnt2Vertical {
    down = "scroll_down";
    up = "scroll_up";
  };

  abnt2Movement = {
    normal =
      abnt2Dirs abnt2Move
      // abnt2GlobalJump {
        left = "jump_view_left";
        down = "jump_view_down";
        up = "jump_view_up";
        right = "jump_view_right";
      }
      // {
        g =
          abnt2Dirs {
            left = "goto_line_start";
            down = "goto_last_line";
            up = "goto_file_start";
            right = "goto_line_end";
          }
          // {
            s = "goto_first_nonwhitespace";
            f = "goto_file";
            a = "goto_last_accessed_file";
            m = "goto_last_modified_file";
            "." = "goto_last_modification";
            d = "goto_definition";
            D = "goto_declaration";
            r = "goto_reference";
            i = "goto_implementation";
            y = "goto_type_definition";
          };
        z = viewMode;
        Z = viewMode;
        "C-w" = windowMode;
        space = {
          w = windowMode;
        };
      };
    select = abnt2Dirs abnt2Extend;
  };
in
{
  config = lib.mkIf (cfg.enable && on "editors") {
    programs.helix.settings.keys = abnt2Movement;
  };
}
