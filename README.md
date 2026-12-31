# neutral.nvim

A minimal "neutral" Neovim colorscheme: **syntax highlighting off by default, transparent background, muted low-saturation palette**, close to the plain look of vim/vi.

## Features

- **Syntax highlighting off by default** — clears legacy regex syntax groups, treesitter captures (`@xxx`) and LSP semantic tokens at the render layer, and stops/blocks the treesitter highlighter. Treesitter parsers still work for folding, indentation and navigation.
- **Transparent background by default** — clears `Normal` / `NormalNC` / `SignColumn` / `FoldColumn` / `TabLineFill` backgrounds so the terminal shows through; can be toggled off to restore the original background.
- **Muted palette** — low-saturation colors derived from a small centralized palette (rose / amber / teal / lavender / sage / slate / graphite).
- **Comments stay colored** even with syntax highlighting off (italic `#7a8590`).
- **Tiny public API** to toggle syntax highlighting and transparency at runtime (e.g. via keymaps or snacks toggles).

## Requirements

- Neovim 0.13+ (tested with 0.13; uses `vim.lsp.semantic_tokens.enable`, `vim.treesitter.start/stop`)

## Installation

Using Neovim's built-in `vim.pack`:

```lua
vim.pack.add({
  "https://github.com/starrobe/neutral.nvim",
})

vim.cmd.colorscheme("neutral")
```

Using lazy.nvim:

```lua
{
  "starrobe/neutral.nvim",
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("neutral")
  end,
}
```

Then set the colorscheme:

```lua
vim.cmd.colorscheme("neutral")
```

## API

```lua
local neutral = require("neutral")

-- Syntax highlighting (default: disabled)
neutral.is_syntax_enabled()        -- boolean
neutral.set_syntax_enabled(true)   -- enable / disable
neutral.toggle_syntax()            -- toggle

-- Transparent background (default: enabled)
neutral.is_transparent_enabled()   -- boolean
neutral.set_transparent_enabled(false)
neutral.toggle_transparent()
```

### Example: snacks.nvim toggles

```lua
Snacks.toggle
  .new({
    id = "syntax_highlight",
    name = "Syntax Highlight",
    get = function()
      return require("neutral").is_syntax_enabled()
    end,
    set = function(state)
      require("neutral").set_syntax_enabled(state)
    end,
  })
  :map("<leader>us")

Snacks.toggle
  .new({
    id = "transparent",
    name = "Transparent Background",
    get = function()
      return require("neutral").is_transparent_enabled()
    end,
    set = function(state)
      require("neutral").set_transparent_enabled(state)
    end,
  })
  :map("<leader>ut")
```

## Palette

| Name | Hex | Usage |
|------|-----|-------|
| rose | `#a06b75` | errors / removed |
| amber | `#a38f63` | warnings / diff change |
| teal | `#6b94a0` | information / progress title |
| lavender | `#9a86c0` | hints / directory / cursor line number |
| sage | `#6aa184` | ok / success / diff add |
| slate | `#7a8590` | comments / secondary text / line numbers |
| graphite | `#4f5258` | selection / search / diff / subtle backgrounds |

## How it works

- `colors/neutral.lua` is the `:colorscheme` entry point; it calls `require("neutral").load()`.
- `lua/neutral/highlight.lua` implements syntax-off: it clears the standard legacy syntax groups and all `@` groups, disables LSP semantic tokens, stops the treesitter highlighter, and wraps `vim.treesitter.start` so automatic highlighter starts are ignored while syntax is disabled. Enabling syntax reloads `neutral` to restore Neovim's default syntax groups, then starts treesitter highlighters.
- `lua/neutral/transparent.lua` saves and clears editor background colors; toggling off restores the saved values.
- `lua/neutral/colors.lua` applies the palette and UI highlight overrides on top.

## License

MIT
