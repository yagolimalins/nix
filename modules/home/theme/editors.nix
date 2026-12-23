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
      hi(0, "Normal", { fg = "${p.text}", bg = "${p.bg}" })
      hi(0, "NormalFloat", { fg = "${p.text}", bg = "${p.surface}" })
      hi(0, "CursorLine", { bg = "${p.surface}" })
      hi(0, "CursorLineNr", { fg = "${p.text}" })
      hi(0, "LineNr", { fg = "${p.muted}" })
      hi(0, "Comment", { fg = "${p.comment}", italic = true })
      hi(0, "Constant", { fg = "${p.yellow}" })
      hi(0, "String", { fg = "${p.ok}" })
      hi(0, "Identifier", { fg = "${p.text}" })
      hi(0, "Function", { fg = "${p.readBlue}" })
      hi(0, "Statement", { fg = "${p.readMagenta}" })
      hi(0, "Keyword", { fg = "${p.readMagenta}" })
      hi(0, "Type", { fg = "${p.warning}" })
      hi(0, "Special", { fg = "${p.readCyan}" })
      hi(0, "Cursor", { fg = "${p.bg}", bg = "${p.readGrey}" })
      hi(0, "Visual", { fg = "${p.text}", bg = "${p.selectionSolid}" })
      hi(0, "Search", { fg = "${p.text}", bg = "${p.selectionSolid}" })
      hi(0, "IncSearch", { fg = "${p.bg}", bg = "${p.readCyan}" })
      hi(0, "StatusLine", { fg = "${p.text}", bg = "${p.surface}" })
      hi(0, "StatusLineNC", { fg = "${p.muted}", bg = "${p.surface}" })
      hi(0, "VertSplit", { fg = "${p.border}" })
      hi(0, "WinSeparator", { fg = "${p.border}" })
      hi(0, "Pmenu", { fg = "${p.text}", bg = "${p.surface}" })
      hi(0, "PmenuSel", { fg = "${p.onAccent}", bg = "${p.accent}" })
      hi(0, "ErrorMsg", { fg = "${p.readRed}" })
      hi(0, "WarningMsg", { fg = "${p.warning}" })
      hi(0, "DiagnosticError", { fg = "${p.readRed}" })
      hi(0, "DiagnosticWarn", { fg = "${p.warning}" })
      hi(0, "DiagnosticInfo", { fg = "${p.readCyan}" })
      hi(0, "DiagnosticHint", { fg = "${p.muted}" })
    '';
  };
}
