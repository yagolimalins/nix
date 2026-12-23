# Neovim — WhiteSur dark colorscheme from lib.mine.palette (package group: editors).
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.theme;
  p = lib.${namespace}.palette;
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
in
{
  config = lib.mkIf (cfg.enable && on "editors") {
    programs.neovim.initLua = lib.mkAfter ''
      vim.cmd("highlight clear")
      vim.g.colors_name = "whitesur"
      local hi = vim.api.nvim_set_hl
      hi(0, "Normal", { fg = "${p.readText}", bg = "${p.bg}" })
      hi(0, "NormalFloat", { fg = "${p.readText}", bg = "${p.surface}" })
      hi(0, "CursorLine", { bg = "${p.surface}" })
      hi(0, "CursorLineNr", { fg = "${p.readText}" })
      hi(0, "LineNr", { fg = "${p.readMuted}" })
      hi(0, "Comment", { fg = "${p.readComment}", italic = true })
      hi(0, "Constant", { fg = "${p.readYellow}" })
      hi(0, "String", { fg = "${p.readGreen}" })
      hi(0, "Identifier", { fg = "${p.readText}" })
      hi(0, "Function", { fg = "${p.readBlue}" })
      hi(0, "Statement", { fg = "${p.readMagenta}" })
      hi(0, "Keyword", { fg = "${p.readMagenta}" })
      hi(0, "Type", { fg = "${p.readOrange}" })
      hi(0, "Special", { fg = "${p.readCyan}" })
      hi(0, "Cursor", { fg = "${p.bg}", bg = "${p.readGrey}" })
      hi(0, "Visual", { fg = "${p.readText}", bg = "${p.selectionSolid}" })
      hi(0, "Search", { fg = "${p.readText}", bg = "${p.selectionSolid}" })
      hi(0, "IncSearch", { fg = "${p.bg}", bg = "${p.readCyan}" })
      hi(0, "StatusLine", { fg = "${p.readText}", bg = "${p.surface}" })
      hi(0, "StatusLineNC", { fg = "${p.readMuted}", bg = "${p.surface}" })
      hi(0, "VertSplit", { fg = "${p.border}" })
      hi(0, "WinSeparator", { fg = "${p.border}" })
      hi(0, "Pmenu", { fg = "${p.readText}", bg = "${p.surface}" })
      hi(0, "PmenuSel", { fg = "${p.onAccent}", bg = "${p.accent}" })
      hi(0, "ErrorMsg", { fg = "${p.readRed}" })
      hi(0, "WarningMsg", { fg = "${p.readOrange}" })
      hi(0, "DiagnosticError", { fg = "${p.readRed}" })
      hi(0, "DiagnosticWarn", { fg = "${p.readOrange}" })
      hi(0, "DiagnosticInfo", { fg = "${p.readCyan}" })
      hi(0, "DiagnosticHint", { fg = "${p.readMuted}" })
      hi(0, "@comment", { fg = "${p.readComment}", italic = true })
      hi(0, "@keyword", { fg = "${p.readMagenta}" })
      hi(0, "@keyword.function", { fg = "${p.readMagenta}" })
      hi(0, "@keyword.return", { fg = "${p.readMagenta}" })
      hi(0, "@function", { fg = "${p.readBlue}" })
      hi(0, "@function.macro", { fg = "${p.readBlue}" })
      hi(0, "@function.builtin", { fg = "${p.readBlue}" })
      hi(0, "@constructor", { fg = "${p.readBlue}" })
      hi(0, "@string", { fg = "${p.readGreen}" })
      hi(0, "@string.escape", { fg = "${p.readCyan}" })
      hi(0, "@string.regexp", { fg = "${p.readOrange}" })
      hi(0, "@constant", { fg = "${p.readYellow}" })
      hi(0, "@constant.builtin", { fg = "${p.readYellow}" })
      hi(0, "@number", { fg = "${p.readYellow}" })
      hi(0, "@boolean", { fg = "${p.readYellow}" })
      hi(0, "@type", { fg = "${p.readOrange}" })
      hi(0, "@type.builtin", { fg = "${p.readOrange}" })
      hi(0, "@attribute", { fg = "${p.readCyan}" })
      hi(0, "@variable", { fg = "${p.readText}" })
      hi(0, "@variable.builtin", { fg = "${p.readBlue}" })
      hi(0, "@variable.parameter", { fg = "${p.readText}" })
      hi(0, "@property", { fg = "${p.readText}" })
      hi(0, "@operator", { fg = "${p.readText}" })
      hi(0, "@punctuation", { fg = "${p.readText}" })
      hi(0, "@tag", { fg = "${p.readBlue}" })
      hi(0, "@label", { fg = "${p.readBlue}" })
      hi(0, "@namespace", { fg = "${p.readBlue}" })
      hi(0, "@module", { fg = "${p.readBlue}" })
      hi(0, "@diff.plus", { fg = "${p.readGreen}" })
      hi(0, "@diff.minus", { fg = "${p.readRed}" })
      hi(0, "@diff.delta", { fg = "${p.readOrange}" })
      hi(0, "@diagnostic.error", { fg = "${p.readRed}" })
      hi(0, "@diagnostic.warning", { fg = "${p.readOrange}" })
      hi(0, "@diagnostic.info", { fg = "${p.readCyan}" })
      hi(0, "@diagnostic.hint", { fg = "${p.readMuted}" })
    '';
  };
}
