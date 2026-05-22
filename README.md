# window-manip.nvim

A modal window manipulation interface for Neovim. Enter a session and switch between
focus, swap, resize, and move modes without leaving your keyboard.

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "Russoul/window-manip.nvim",
  config = function()
    require("window-manip").setup({})
  end,
}
```

## Configuration

All options and their defaults:

```lua
require("window-manip").setup({
  keys = {
    left  = "j",
    up    = "i",
    down  = "k",
    right = "l",
  },
  resize_step          = 5,
  vertical_resize_step = nil, -- falls back to resize_step
  horizontal_resize_step = nil, -- falls back to resize_step
})
```

## Usage

Call `require("window-manip").start(mode, one_time)` to enter a session.

- `mode`: initial mode — `"focus"`, `"swap"`, `"resize"`, or `"move"`
- `one_time`: if `true`, exit after a single action

Example keymaps:

```lua
local wm = require("window-manip")
vim.keymap.set("n", "<C-w>w", function() wm.start("focus", false) end)
```

### Modes

| Key | Action |
|-----|--------|
| `s` | switch to swap mode |
| `m` | switch to move mode |
| `r` | switch to resize mode |
| `f` | switch to focus mode |
| `Esc` | exit session |

**focus** — navigate between windows (`left/up/down/right`), split (`h`/`v`), close (`x`/`q`)

**swap** — swap current window's buffer with a neighbour (`left/up/down/right`)

**resize** — grow/shrink the current window (`left/up/down/right`), equalise (`=`), maximise height (`_`)

**move** — move the current window to a screen edge (`left/up/down/right`), split (`h`/`v`), close (`x`/`q`)
