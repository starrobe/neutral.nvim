-- =============================================================================
-- Neutral colorscheme
--
-- Public API:
--   require("neutral").load()                       -- load colorscheme
--   require("neutral").toggle_syntax()              -- toggle syntax highlighting
--   require("neutral").set_syntax_enabled(enable)   -- default: false
--   require("neutral").is_syntax_enabled()
--   require("neutral").toggle_transparent()         -- toggle transparent background
--   require("neutral").set_transparent_enabled(enable) -- default: true
--   require("neutral").is_transparent_enabled()
-- =============================================================================

local colors = require("neutral.colors")
local highlight = require("neutral.highlight")
local transparent = require("neutral.transparent")

local M = {}

--- Apply all theme layers on top of freshly reset highlight groups.
function M.apply()
  highlight.apply()
  transparent.apply()
  colors.apply()
end

--- Load the Neutral colorscheme.
--- Called by `colors/neutral.lua` when `:colorscheme neutral` is executed.
function M.load()
  vim.o.background = "dark"
  vim.cmd("highlight clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end
  vim.g.colors_name = "neutral"
  M.apply()
end

--- Enable or disable syntax highlighting (default: disabled).
--- Enabling reloads the colorscheme to restore Neovim's default syntax groups,
--- then re-applies the Neutral UI colors and starts treesitter highlighters.
--- @param enable boolean
function M.set_syntax_enabled(enable)
  enable = not not enable
  if enable == highlight.is_enabled() then
    return
  end
  highlight.set_enabled_state(enable)
  if vim.g.colors_name ~= "neutral" then
    return
  end
  if enable then
    vim.cmd.colorscheme("neutral")
  else
    highlight.clear()
    colors.apply()
  end
end

--- Toggle syntax highlighting.
function M.toggle_syntax()
  M.set_syntax_enabled(not highlight.is_enabled())
end

--- @return boolean
function M.is_syntax_enabled()
  return highlight.is_enabled()
end

--- Enable or disable transparent background (default: enabled).
--- @param enable boolean
function M.set_transparent_enabled(enable)
  transparent.set_enabled(enable)
end

--- Toggle transparent background.
function M.toggle_transparent()
  M.set_transparent_enabled(not transparent.is_enabled())
end

--- @return boolean
function M.is_transparent_enabled()
  return transparent.is_enabled()
end

return M
