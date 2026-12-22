# Anki ReColor config — WhiteSur dark (lib.mine.palette).
# Entry shape: [ label, light, dark, cssVar ] — both themes use WhiteSur (dark UI).
{ lib, namespace }:

let
  p = lib.${namespace}.palette;
  dual = label: hex: css: [
    label
    hex
    hex
    css
  ];
in
{
  colors = {
    ACCENT_CARD = dual "Card mode" p.accent "--accent-card";
    ACCENT_DANGER = dual "Danger" p.urgent "--accent-danger";
    ACCENT_NOTE = dual "Note mode" p.cyan "--accent-note";
    BORDER = dual "Border" p.border "--border";
    BORDER_FOCUS = dual "Border (focused input)" p.accent "--border-focus";
    BORDER_STRONG = dual "Border (strong)" p.muted "--border-strong";
    BORDER_SUBTLE = dual "Border (subtle)" p.surface "--border-subtle";
    BUTTON_BG = dual "Button background" p.surface "--button-bg";
    BUTTON_DISABLED = dual "Button background (disabled)" p.muted "--button-disabled";
    BUTTON_HOVER = dual "Button background (hover)" p.border [
      "--button-gradient-start"
      "--button-gradient-end"
    ];
    BUTTON_HOVER_BORDER = dual "Button border (hover)" p.accent "--button-hover-border";
    BUTTON_PRIMARY_BG = dual "Button Primary Bg" p.accent "--button-primary-bg";
    BUTTON_PRIMARY_DISABLED = dual "Button Primary Disabled" p.muted "--button-primary-disabled";
    BUTTON_PRIMARY_GRADIENT_END = dual "Button Primary Gradient End" p.cyan "--button-primary-gradient-end";
    BUTTON_PRIMARY_GRADIENT_START =
      dual "Button Primary Gradient Start" p.accent "--button-primary-gradient-start";
    CANVAS = dual "Background" p.bg [
      "--canvas"
      "--bs-body-bg"
    ];
    CANVAS_CODE = dual "Code editor background" p.surface "--canvas-code";
    CANVAS_ELEVATED = dual "Background (elevated)" p.surface "--canvas-elevated";
    CANVAS_GLASS = dual "Background (transparent text surface)" p.bg "--canvas-glass";
    CANVAS_INSET = dual "Background (inset)" p.surface "--canvas-inset";
    CANVAS_OVERLAY = dual "Background (menu & tooltip)" p.surface "--canvas-overlay";
    FG = dual "Text" p.text [
      "--fg"
      "--bs-body-color"
    ];
    FG_DISABLED = dual "Text (disabled)" p.muted "--fg-disabled";
    FG_FAINT = dual "Text (faint)" p.muted "--fg-faint";
    FG_LINK = dual "Text (link)" p.cyan "--fg-link";
    FG_SUBTLE = dual "Text (subtle)" p.muted "--fg-subtle";
    FLAG_1 = dual "Flag 1" p.urgent "--flag-1";
    FLAG_2 = dual "Flag 2" p.warning "--flag-2";
    FLAG_3 = dual "Flag 3" p.ok "--flag-3";
    FLAG_4 = dual "Flag 4" p.accent "--flag-4";
    FLAG_5 = dual "Flag 5" p.purple "--flag-5";
    FLAG_6 = dual "Flag 6" p.cyan "--flag-6";
    FLAG_7 = dual "Flag 7" p.purple "--flag-7";
    HIGHLIGHT_BG = dual "Highlight background" "${p.accent}40" "--highlight-bg";
    HIGHLIGHT_FG = dual "Highlight text" p.text "--highlight-fg";
    SCROLLBAR_BG = dual "Scrollbar background" p.surface "--scrollbar-bg";
    SCROLLBAR_BG_ACTIVE = dual "Scrollbar background (active)" p.border "--scrollbar-bg-active";
    SCROLLBAR_BG_HOVER = dual "Scrollbar background (hover)" p.surface "--scrollbar-bg-hover";
    SELECTED_BG = dual "Selected Bg" p.accent "--selected-bg";
    SELECTED_FG = dual "Selected Fg" p.onAccent "--selected-fg";
    SHADOW = dual "Shadow" p.surface "--shadow";
    SHADOW_FOCUS = dual "Shadow (focused input)" p.accent "--shadow-focus";
    SHADOW_INSET = dual "Shadow (inset)" p.surface "--shadow-inset";
    SHADOW_SUBTLE = dual "Shadow (subtle)" p.surface "--shadow-subtle";
    STATE_BURIED = dual "Buried" p.warning "--state-buried";
    STATE_LEARN = dual "Learn" p.warning "--state-learn";
    STATE_MARKED = dual "Marked" p.cyan "--state-marked";
    STATE_NEW = dual "New" p.accent "--state-new";
    STATE_REVIEW = dual "Review" p.ok "--state-review";
    STATE_SUSPENDED = dual "Suspended" p.warning "--state-suspended";
  };
  version = {
    major = 3;
    minor = 3;
  };
}
