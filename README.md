# minmax.nvim

A minimal, terminal-inspired colorscheme family for Neovim. Built around phosphor tones, restrained accents, opaque dark editor surfaces, and clear syntax hierarchy.

## Variants

| Colorscheme | Character |
| --- | --- |
| `minmax-phosphor` | Phosphor green signature with soft spectral accents |
| `minmax-mono` | Soft monochrome green |
| `minmax-amber` | Warm amber with green details |
| `minmax-oxide` | Muted oxidized tones with copper accents |

The original `minmax` name remains an alias for `minmax-phosphor`.

## Installation

With lazy.nvim:

```lua
{
  "soulz3r/minmax.nvim",
  lazy = false,
  priority = 1000,
}
```

Choose a variant directly:

```lua
vim.cmd.colorscheme("minmax-phosphor")
-- minmax-mono
-- minmax-amber
-- minmax-oxide
```

No globals, setup calls, or custom commands are required.

## Design

- Four distinct palettes sharing one visual language.
- Opaque variant-matched backgrounds for editor windows, floating windows, and completion menus.
- One consistent muted border color across native floats, completion menus, documentation popups, pickers, and plugin windows. In Phosphor this is graphite `#414458` on `#151822`.
- Deliberate syntax hierarchy with selective bold for keywords, functions, types, declarations, and headings.
- Traditional Vim highlight groups and modern Tree-sitter captures.
- Neovim diagnostics, LSP, diff, statusline, and common plugin highlight groups.
- C and C++ syntax support, with emphasis on readable declarations and control flow.
- No external dependencies.

## Terminal ports

The same four palettes are available outside Neovim:

| Variant | WezTerm | Termux | fzf |
| --- | --- | --- | --- |
| Phosphor | `ports/wezterm/minmax-phosphor.toml` | `ports/termux/minmax-phosphor.properties` | `ports/fzf/minmax-phosphor.sh` |
| Mono | `ports/wezterm/minmax-mono.toml` | `ports/termux/minmax-mono.properties` | `ports/fzf/minmax-mono.sh` |
| Amber | `ports/wezterm/minmax-amber.toml` | `ports/termux/minmax-amber.properties` | `ports/fzf/minmax-amber.sh` |
| Oxide | `ports/wezterm/minmax-oxide.toml` | `ports/termux/minmax-oxide.properties` | `ports/fzf/minmax-oxide.sh` |

The Neovim and terminal ports share the same Phosphor identity: a cool graphite base (#151822), a soft neutral foreground (#C6CAD8), and a luminous green signature (#B8E49B). Green remains the defining accent, while muted cyan, blue, violet, rose, amber, and yellow provide a restrained spectral syntax and status hierarchy. ANSI slots stay visually distinct instead of collapsing every accent into green. WezTerm keeps ten additional Minmax colors at indexes 16-25 for semantic styling; indexes 26-255 remain untouched. Bash `LS_COLORS` uses portable ANSI codes, so its file-type colors do not depend on WezTerm-specific indexes.

### WezTerm

Put the chosen TOML file in a directory WezTerm scans for color schemes. On Windows, the most reliable option is to point `color_scheme_dirs` at the checked-out port directory:

```lua
config.color_scheme_dirs = { "D:/path/to/minmax.nvim/ports/wezterm" }
config.color_scheme = "minmax-phosphor"
```

On POSIX systems, WezTerm also searches `~/.config/wezterm/colors`.

The terminal background stays opaque for legible terminal applications. The Neovim colorscheme uses its own opaque, variant-specific editor background. The terminal port changes do not alter the Neovim highlight palette.

### Termux

Copy the chosen terminal palette to `~/.termux/colors.properties`, then reload:

```sh
cp ports/termux/minmax-phosphor.properties ~/.termux/colors.properties
termux-reload-settings
```

For Termux Launcher, install the separate Phosphor interface palette too:

```sh
cp ports/termux/minmax-phosphor-launcher.properties ~/.termux/launcher-theme.properties
termux-reload-settings
```

The terminal palette controls text and ANSI colours. The launcher palette controls interface surfaces and accents, including the dock, keyboard, app drawer, and command palette. They can be used together; the launcher palette also works with wallpaper colours enabled.

### fzf

Source the matching shell file from your shell startup:

```sh
source /path/to/minmax.nvim/ports/fzf/minmax-phosphor.sh
```

fzf uses the same graphite background and muted selection surface as the editor. The prompt and main selection retain the Phosphor green signature, while info, pointer, marker, spinner, matches, and borders use distinct soft spectral accents for clear status separation.

## License

MIT
