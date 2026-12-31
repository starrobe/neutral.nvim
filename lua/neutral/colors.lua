-- =============================================================================
-- Neutral palette and highlight overrides
--
-- Covers UI messages, search, selection, completion menu, floats/tabs,
-- directory, gutters/line numbers, diff, diagnostics, LSP, multicursor and
-- comment colors. Comment color is kept even when syntax highlighting is off.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Palette (muted, low saturation)
-- -----------------------------------------------------------------------------
local c = {
  rose = "#a06b75", -- errors
  amber = "#a38f63", -- warnings
  teal = "#6b94a0", -- information
  lavender = "#9a86c0", -- hints / directories
  sage = "#6aa184", -- ok / success
  slate = "#7a8590", -- comments / secondary text
  graphite = "#4f5258", -- selection / search / invisible chars / diff backgrounds
}

local M = {}

M.palette = c

--- Apply all color overrides (call after `highlight clear` / colorscheme load).
function M.apply()
  -- NormalFloat background (used for float title/footer and completion menu)
  local float_bg = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false }).bg

  -- ---------------------------------------------------------------------------
  -- Comments (independent of syntax highlighting switch)
  -- ---------------------------------------------------------------------------
  -- Covers legacy regex syntax (Comment), treesitter (@comment / @comment.documentation)
  -- and LSP semantic tokens (@lsp.type.comment)
  local comment_hl = { fg = c.slate, italic = true }
  vim.api.nvim_set_hl(0, "Comment", comment_hl)
  vim.api.nvim_set_hl(0, "@comment", comment_hl)
  vim.api.nvim_set_hl(0, "@comment.documentation", comment_hl)
  vim.api.nvim_set_hl(0, "@lsp.type.comment", comment_hl)

  -- ---------------------------------------------------------------------------
  -- Messages
  -- ---------------------------------------------------------------------------
  -- Question: hit-enter prompt -- explicitly use Normal foreground
  vim.api.nvim_set_hl(0, "Question", { link = "Normal" })
  -- MoreMsg: more-prompt and progress message title (e.g. :packupdate "vim.pack")
  vim.api.nvim_set_hl(0, "MoreMsg", { fg = c.teal })

  -- Mode message (showmode: -- INSERT -- / -- NORMAL -- etc) -- link to Normal
  vim.api.nvim_set_hl(0, "ModeMsg", { link = "Normal" })

  -- Error/warning messages
  vim.api.nvim_set_hl(0, "ErrorMsg", { fg = c.rose })
  vim.api.nvim_set_hl(0, "WarningMsg", { fg = c.amber })
  -- Success messages and progress title with status=success
  vim.api.nvim_set_hl(0, "OkMsg", { fg = c.sage })

  -- Message area / command-line input uses Normal foreground
  vim.api.nvim_set_hl(0, "MsgArea", { link = "Normal" })
  -- Message separator and shell stdout / stderr messages
  vim.api.nvim_set_hl(0, "MsgSeparator", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "StdoutMsg", { fg = c.slate })
  vim.api.nvim_set_hl(0, "StderrMsg", { fg = c.rose })

  -- ---------------------------------------------------------------------------
  -- Search and invisible characters
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "IncSearch", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "CurSearch", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "Search", { bg = c.graphite }) -- Substitute links to Search
  vim.api.nvim_set_hl(0, "SpecialKey", { fg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- Selection and matching
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "Visual", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "VisualNOS", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "MatchParen", { bg = c.graphite, bold = true })
  vim.api.nvim_set_hl(0, "Conceal", { fg = c.slate })
  vim.api.nvim_set_hl(0, "Title", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "WildMenu", { bg = c.graphite, bold = true })

  -- ---------------------------------------------------------------------------
  -- Completion menu
  -- ---------------------------------------------------------------------------
  -- Menu background follows NormalFloat's dark background; selected item uses graphite
  vim.api.nvim_set_hl(0, "Pmenu", { bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuSel", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "PmenuKind", { fg = c.lavender, bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuKindSel", { link = "PmenuSel" })
  vim.api.nvim_set_hl(0, "PmenuExtra", { fg = c.slate, bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuExtraSel", { link = "PmenuSel" })
  vim.api.nvim_set_hl(0, "PmenuSbar", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "PmenuThumb", { bg = c.slate })
  vim.api.nvim_set_hl(0, "PmenuBorder", { fg = c.graphite, bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuShadow", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "PmenuShadowThrough", { bg = c.graphite })
  -- Remove bold match highlighting in completion menu
  vim.api.nvim_set_hl(0, "PmenuMatch", { link = "Pmenu" })
  vim.api.nvim_set_hl(0, "PmenuMatchSel", { link = "PmenuSel" })
  -- 0.13 completion hints / preinsert / snippet placeholders
  vim.api.nvim_set_hl(0, "ComplHint", { fg = c.slate })
  vim.api.nvim_set_hl(0, "ComplHintMore", { fg = c.teal })
  vim.api.nvim_set_hl(0, "ComplMatchIns", { fg = c.amber, bold = true })
  vim.api.nvim_set_hl(0, "PreInsert", { fg = c.sage })
  vim.api.nvim_set_hl(0, "SnippetTabstop", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "SnippetTabstopActive", { bg = c.graphite, bold = true, underline = true })

  -- ---------------------------------------------------------------------------
  -- snacks.nvim notifier
  -- ---------------------------------------------------------------------------
  -- Keep opaque NormalFloat background, remove diagnostic colors; plain group
  -- is used as a no-color link target because snacks re-links with `default`.
  vim.api.nvim_set_hl(0, "SnacksNotifierPlain", {})
  for _, level in ipairs({ "Error", "Warn", "Info", "Debug", "Trace" }) do
    for _, part in ipairs({ "", "Title", "Footer", "Border" }) do
      vim.api.nvim_set_hl(0, "SnacksNotifier" .. part .. level, { link = "NormalFloat" })
    end
    vim.api.nvim_set_hl(0, "SnacksNotifierIcon" .. level, { link = "SnacksNotifierPlain" })
  end
  vim.api.nvim_set_hl(0, "SnacksNotifierHistory", { link = "NormalFloat" })
  vim.api.nvim_set_hl(0, "SnacksNotifierHistoryTitle", { link = "SnacksNotifierPlain" })
  vim.api.nvim_set_hl(0, "SnacksNotifierHistoryDateTime", { link = "SnacksNotifierPlain" })

  -- ---------------------------------------------------------------------------
  -- Floating windows / tabline / winbar
  -- ---------------------------------------------------------------------------
  if float_bg then
    vim.api.nvim_set_hl(0, "FloatTitle", { bg = float_bg, update = true })
    vim.api.nvim_set_hl(0, "FloatFooter", { bg = float_bg, update = true })
  end
  vim.api.nvim_set_hl(0, "FloatBorder", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "FloatShadow", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "FloatShadowThrough", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "TabLine", { fg = c.slate })
  vim.api.nvim_set_hl(0, "TabLineSel", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "WinBar", { fg = c.slate, bold = true })
  vim.api.nvim_set_hl(0, "WinBarNC", { fg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- Diagnostics
  -- ---------------------------------------------------------------------------
  -- DiagnosticXxx fg is inherited by virtual text / float links;
  -- DiagnosticUnderlineXxx sp controls squiggle colors (update keeps underline).
  local diag_colors = {
    { "Error", c.rose },
    { "Warn", c.amber },
    { "Info", c.teal },
    { "Hint", c.lavender },
    { "Ok", c.sage },
  }
  for _, d in ipairs(diag_colors) do
    vim.api.nvim_set_hl(0, "Diagnostic" .. d[1], { fg = d[2] })
    vim.api.nvim_set_hl(0, "DiagnosticUnderline" .. d[1], { sp = d[2], update = true })
  end

  -- ---------------------------------------------------------------------------
  -- Directory
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "Directory", { fg = c.lavender })

  -- ---------------------------------------------------------------------------
  -- Gutters / line numbers / folds / window separators
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "EndOfBuffer", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "NonText", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "Whitespace", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "Folded", { fg = c.slate, bg = c.graphite })
  vim.api.nvim_set_hl(0, "FoldColumn", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "LineNr", { fg = c.slate })
  vim.api.nvim_set_hl(0, "LineNrAbove", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "LineNrBelow", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "WinSeparator", { fg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- Cursor line / color column / quickfix
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "CursorLine", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "ColorColumn", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "QuickFixLine", { bg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- Diff (used by :DiffOrig / diff mode)
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "DiffAdd", { fg = c.sage })
  vim.api.nvim_set_hl(0, "DiffChange", { fg = c.amber })
  vim.api.nvim_set_hl(0, "DiffText", { fg = c.amber, bg = c.graphite })
  vim.api.nvim_set_hl(0, "DiffDelete", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "DiffTextAdd", { fg = c.sage, bg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- packupdate confirmation buffer (nvim-pack filetype)
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "Added", { fg = c.sage })
  vim.api.nvim_set_hl(0, "Removed", { fg = c.rose })

  -- ---------------------------------------------------------------------------
  -- LSP / multicursor
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "LspInlayHint", { fg = c.slate, italic = true })
  vim.api.nvim_set_hl(0, "LspCodeLens", { fg = c.slate })
  vim.api.nvim_set_hl(0, "LspCodeLensSeparator", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceText", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceRead", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceTarget", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceWrite", { bg = c.graphite, underline = true })
  vim.api.nvim_set_hl(0, "LspSignatureActiveParameter", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "MCursor", { fg = c.teal, bold = true })
  vim.api.nvim_set_hl(0, "MCursorVisual", { bg = c.graphite })
end

return M
