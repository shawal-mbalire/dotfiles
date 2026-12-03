# AGENTS.md — tmux Configuration Guide

Guidance for editing and maintaining this tmux configuration (`dot-config/tmux`).

## Stack & Environment
- **Base**: `tmux 3.8+` with TPM (`tmux-plugins/tpm`) installed under `~/.config/tmux/plugins/` (gitignored)
- **Terminal**: Kitty with Catppuccin Mocha (`background_opacity 0.85`, `background_blur 32`; ANSI `magenta` = `#f5c2e7` Catppuccin Mocha pink)
- **Task Runner**: `just` (`justfile` handles `deps`, `setup`, `reload`, `debug`)
- **Dependencies**: `fzf` (`0.75+`), `zoxide`, `neovim`, `tmux`

---

## Preferences & Rules

Follow these conventions unless the user explicitly asks to change them:

1. **Single-file configuration**
   - Keep all tmux configuration in `tmux.conf` (with optional machine-local overrides in gitignored `tmux.local.conf`).
   - Do not commit anything under `plugins/` (managed via TPM and `just setup`).
2. **Core behavior & ergonomics**
   - **Prefix**: `C-Space`
   - **Vi mode**: `mode-keys vi` with `v` / `C-v` / `y` copy-mode bindings and `tmux-yank` + `set-clipboard on`.
   - **Indexing**: 1-based windows (`base-index 1`), 1-based panes (`pane-base-index 1`), `renumber-windows on`.
   - **Zero latency & passthrough**: `escape-time 0`, `allow-passthrough on` (required for Kitty graphics / `tersh.nvim` and OSC passthrough), `default-terminal 'tmux-256color'`, RGB override.
   - **Splits & navigation**: `"` / `%` split in `#{pane_current_path}`; prefix `h/j/k/l` select panes; `M-h/j/k/l` resize panes by 5; `christoomey/vim-tmux-navigator` for seamless Neovim navigation.
   - **Reload**: `prefix + C-r` sources `~/.config/tmux/tmux.conf` (`r` is unbound).
3. **Theme & transparency**
   - **Theme**: `shawal-mbalire/catppuccin-tmux` (`mocha` flavour), top status bar (`status-position top`), rounded pill separators (`` / ``), `session` on the left, `date_time` + `battery` on the right, transparent status background (`@catppuccin_status_background "default"`).
   - **Transparent popups & menus**: tmux 3.8 defaults `popup-style` and `menu-style` to an opaque `bg=themedarkgrey`. Always keep `popup-style "bg=default"`, `popup-border-style "fg=magenta,bg=default"`, `menu-style "bg=default"`, and `menu-border-style "fg=magenta,bg=default"` so Kitty's translucent background shows through.
   - **fzf transparency**: Every fzf-backed popup (`sessionx`, `tmux-fzf`, `tmux-fzf-url`) must set `--color=bg:-1,gutter:-1,...` (and `preview-bg:-1` where previews exist) so neither fzf's canvas, preview, nor left gutter paints an opaque background.
4. **Unified FloaX-style floating borders**
   - All tmux floating windows (popups, menus, and fzf popups) must share FloaX's border look: **rounded** lines in **magenta** (`#f5c2e7` in Kitty Mocha), matching Neovim's floating window borders (`winborder = "rounded"` + Catppuccin `pink`).
   - Set via `popup-border-lines "rounded"`, `menu-border-lines "rounded"`, `popup-border-style "fg=magenta,bg=default"`, `@floax-border-color 'magenta'`, and `--border=rounded` + `border:magenta,preview-border:magenta,label:magenta,preview-label:magenta` on fzf plugins.

---

## Current Layout

```text
dot-config/tmux/
├── AGENTS.md           # This guide
├── .gitignore          # Ignores plugins/** and tmux.local.conf
├── justfile            # deps, setup (TPM + plugins), reload, debug
├── tmux.conf           # Complete tmux config (options, keybinds, theme, plugins)
└── plugins/            # TPM-managed plugins (gitignored)
```

---

## Plugins & Keybinds

| Plugin | Keybind / Role | Notes |
| --- | --- | --- |
| `tmux-plugins/tpm` | Plugin manager | Bootstrapped at the end of `tmux.conf` via `run-shell -b` |
| `shawal-mbalire/catppuccin-tmux` | Statusline theme | Mocha flavour, top bar, `session` left, `date_time battery` right |
| `tmux-plugins/tmux-battery` | Battery status module | Consumed by `catppuccin-tmux` right status |
| `omerxx/tmux-floax` | `prefix + p` | 80%×80% rounded magenta floating scratch session, `change-path true` |
| `omerxx/tmux-sessionx` | `prefix + s` | Session picker (`s` unbound first); rounded magenta border, transparent bg |
| `sainnhe/tmux-fzf` | `prefix + F` (default) | Configured via `TMUX_FZF_OPTIONS` with rounded magenta border & transparent bg |
| `wfxr/tmux-fzf-url` | `prefix + u` (default) | 2000-line history, 60%×30% popup, rounded magenta border & transparent bg |
| `tmux-plugins/tmux-yank` | Copy-mode `y` | System clipboard integration |
| `christoomey/vim-tmux-navigator` | `C-h/j/k/l/\` | Paired with `dot-config/nvim/lua/plugins/tmux.lua` |

---

## Verification Checklist

After modifying `tmux.conf`:

```bash
# Reload running tmux server
tmux source-file ~/.config/tmux/tmux.conf

# Verify popup & menu styles (rounded magenta border, transparent bg)
tmux show-options -gw | grep -E 'popup|menu'

# Verify fzf popup plugin options
tmux show-options -g | grep -E 'sessionx-(_built-fzf-opts|additional-options)|fzf-url-fzf-options|floax-'
tmux showenv -g TMUX_FZF_OPTIONS
```
