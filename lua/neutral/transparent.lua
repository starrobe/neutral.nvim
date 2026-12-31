-- =============================================================================
-- Transparent background switch
--
-- Vim/vi don't set a background color, so the terminal's transparent
-- background shows through. Colorschemes normally give Normal an opaque
-- background; this module clears the background of editor-level groups and
-- saves their original values so transparency can be toggled off again.
-- =============================================================================

local M = {}

-- Default state: transparent background enabled
local enabled = true

-- Editor background groups cleared for transparency
local bg_groups = {
  "Normal", -- main text background
  "NormalNC", -- non-current window background
  "SignColumn", -- sign column
  "FoldColumn", -- fold column
  "TabLineFill", -- tabline empty area
}

-- Saved original backgrounds: group -> color value
local saved = {}

--- Save original background colors and clear them for transparency.
local function clear_bg()
  saved = {}
  for _, group in ipairs(bg_groups) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    saved[group] = hl.bg
    if hl.bg then
      -- update = true keeps other attributes (e.g. fg)
      vim.api.nvim_set_hl(0, group, { bg = "NONE", update = true })
    end
  end
end

--- Restore saved background colors.
local function restore_bg()
  for _, group in ipairs(bg_groups) do
    local bg = saved[group]
    if bg then
      vim.api.nvim_set_hl(0, group, { bg = bg, update = true })
    end
  end
  saved = {}
end

--- Apply the current state on freshly reset highlight groups.
function M.apply()
  if enabled then
    clear_bg()
  else
    -- Backgrounds are already at their default values after highlight clear.
    saved = {}
  end
end

--- Enable or disable transparency (idempotent).
--- @param enable boolean
function M.set_enabled(enable)
  if enable == enabled then
    return
  end
  enabled = enable
  if enable then
    clear_bg()
  else
    restore_bg()
  end
end

--- Toggle transparency.
function M.toggle()
  M.set_enabled(not enabled)
end

--- Re-apply transparency (e.g. after reloading the colorscheme).
function M.reapply()
  if enabled then
    clear_bg()
  end
end

--- @return boolean
function M.is_enabled()
  return enabled
end

return M
