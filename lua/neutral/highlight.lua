-- =============================================================================
-- Syntax highlighting switch (emulates `:syntax off` / `:syntax on`)
--
-- Neovim's syntax highlighting has three independent sources:
--   1. legacy regex syntax groups (Comment / String / Keyword / ...)
--   2. treesitter captures (@xxx)
--   3. LSP semantic tokens (@lsp.xxx)
--
-- Neutral disables syntax highlighting by default at the render level:
-- clears syntax-related highlight groups, disables LSP semantic tokens and
-- stops/blocks the treesitter highlighter (parsers still work for folds,
-- indentation and navigation). UI highlights are unaffected.
--
-- Enabling syntax reloads the Neutral colorscheme (restoring Neovim default
-- syntax groups), re-enables semantic tokens and starts treesitter highlighters.
-- =============================================================================

local M = {}

-- Default state: syntax highlighting disabled
local enabled = false

local raw_treesitter_start = vim.treesitter.start

-- Block automatic treesitter highlighter starts while syntax is disabled.
-- Neovim 0.13 builtin ftplugins (lua/markdown/help/query) and snacks.quickfile
-- call vim.treesitter.start() automatically; this gate keeps the highlighter
-- off unless syntax highlighting is explicitly enabled.
vim.treesitter.start = function(buf, lang)
  if enabled or vim.g.colors_name ~= "neutral" then
    return raw_treesitter_start(buf, lang)
  end
end

-- Standard legacy syntax groups (see :h group-name)
local std_syntax_groups = {
  "Comment",
  "Constant",
  "String",
  "Character",
  "Number",
  "Boolean",
  "Float",
  "Identifier",
  "Function",
  "Statement",
  "Conditional",
  "Repeat",
  "Label",
  "Operator",
  "Keyword",
  "Exception",
  "PreProc",
  "Include",
  "Define",
  "Macro",
  "PreCondit",
  "Type",
  "StorageClass",
  "Structure",
  "Typedef",
  "Special",
  "SpecialChar",
  "Tag",
  "Delimiter",
  "SpecialComment",
  "Debug",
  "Underlined",
  "Ignore",
  "Error",
  "Todo",
}

--- Clear all syntax-related groups:
--- legacy standard groups + treesitter (@xxx) + LSP semantic (@lsp.xxx).
local function clear_syntax_groups()
  for _, group in ipairs(std_syntax_groups) do
    vim.api.nvim_set_hl(0, group, {})
  end
  for _, group in ipairs(vim.fn.getcompletion("@", "highlight")) do
    vim.api.nvim_set_hl(0, group, {})
  end
end

--- Start treesitter highlighters for all loaded buffers.
local function start_treesitter_highlighters()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      -- Ignore buffers without an available/valid parser
      pcall(raw_treesitter_start, buf)
    end
  end
end

--- Stop treesitter highlighters for all loaded buffers.
local function stop_treesitter_highlighters()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      pcall(vim.treesitter.stop, buf)
    end
  end
end

-- When syntax is enabled, start treesitter highlighter for newly opened buffers.
local augroup = vim.api.nvim_create_augroup("neutral_highlight", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  callback = function(ev)
    if enabled and vim.g.colors_name == "neutral" then
      pcall(raw_treesitter_start, ev.buf)
    end
  end,
})

--- @return boolean
function M.is_enabled()
  return enabled
end

--- Update internal state without applying highlights.
--- @param value boolean
function M.set_enabled_state(value)
  enabled = not not value
end

--- Apply current syntax state. Highlight groups must already be at their
--- default state (after `highlight clear` / colorscheme load).
function M.apply()
  if enabled then
    vim.lsp.semantic_tokens.enable(true)
    start_treesitter_highlighters()
  else
    vim.lsp.semantic_tokens.enable(false)
    clear_syntax_groups()
    stop_treesitter_highlighters()
  end
end

--- Clear syntax groups, disable semantic tokens and stop treesitter highlighters.
function M.clear()
  vim.lsp.semantic_tokens.enable(false)
  clear_syntax_groups()
  stop_treesitter_highlighters()
end

return M
