# AGENTS.md — Neovim Configuration Guide

Guidance for editing and maintaining this Neovim configuration (`dot-config/nvim`).

## Stack & Environment
- **Base**: Neovim `0.12+` + LazyVim `v16+` + `lazy.nvim` (pinned via `lazy-lock.json`)
- **Formatting**: `stylua` (`stylua.toml`: 2-space indent, 120-char column width)
- **Shell**: Login shell may be Nushell; `vim.o.shell` is intentionally pinned to `bash` (`-c`) for plugin compatibility
- **Dependencies**: `git`, `rg`, `fd`, `lazygit`, `fzf`, `curl`, `tree-sitter` CLI

---

## Preferences & Architectural Rules

Follow these conventions strictly unless the user explicitly asks to change them:

1. **Minimal, flat directory structure**
   - Keep only `lua/config/`, `lua/plugins/`, `lua/plugins/lang/`, and `lua/util/`.
   - Do **not** introduce extra top-level folders such as `ftdetect/` or `after/ftplugin/`.
2. **One file per language (`lua/plugins/lang/<lang>.lua`)**
   - Collect *all* custom settings for a language (LSP overrides, Mason tools, Treesitter parsers, formatters, linters, custom filetypes, Treesitter language aliases, buffer-local `FileType` options, and extra plugins) in a single file using `require("util.lsp").lang(...)`.
   - Name files to match LazyVim's language extra name when applicable (e.g. `dart.lua`, `cpp.lua`, `python.lua`).
3. **Delta-only overrides**
   - Only create or add to a `lua/plugins/lang/<lang>.lua` file when overriding LazyVim defaults or adding a language without a LazyVim extra.
   - Do **not** duplicate LSP `cmd`/settings, `conform.nvim` formatters, or `nvim-treesitter` parsers already supplied by LazyVim core or imported extras.
   - Do **not** create a monolithic `treesitter.lua` parser list.
4. **Explicit extras in `lua/config/lazy.lua`**
   - Manage all LazyVim extras explicitly in `lua/config/lazy.lua` (keep `lazyvim.json` at `"extras": []`).
   - Preserve LazyVim's internal priority ordering:
     1. `dap.core`, `test.core`
     2. Editor, coding, AI, LSP (`telescope`, `copilot`, `luasnip`, `dial`, `inc-rename`, `refactoring`, `neoconf`)
     3. `formatting.prettier`, `linting.eslint`
     4. Languages (`lang.typescript` before `lang.angular`, plus all other language extras)
     5. Utilities (`util.dot`, `util.mini-hipatterns`, `util.startuptime`)
   - Keep **all 20 language extras** enabled unless the user asks to prune them.
5. **Picker, sessions, theme & UX**
   - **Picker**: Keep **Telescope** (`lazyvim.plugins.extras.editor.telescope` + `vim.g.lazyvim_picker = "telescope"` in `lua/config/options.lua`).
   - **Sessions**: Use LazyVim's default **`folke/persistence.nvim`** (integrates with Snacks Dashboard).
   - **Theme**: `catppuccin-nvim` (explicit name so Neovim 0.12's built-in `catppuccin.vim` does not shadow the plugin) with `lazy = false`, `transparent_background = true`, transparent floats/`Pmenu`, and FloaX-matching rounded `pink` (`#f5c2e7`) borders (`vim.opt.winborder = "rounded"`, `lazy.nvim` `ui.border = "rounded"`, `noice.nvim` `presets.lsp_doc_border = true`).
   - **Options**: `vim.opt.mouse = ""`, `vim.opt.title = true`, `vim.opt.winborder = "rounded"`.
   - **Lazy loading**: Lazy-load custom plugins via `cmd`/`keys`/`ft`/`event` where possible. Keep `rocks = { enabled = false }` in `lazy.setup()`.
6. **CWD-as-root policy**
   - `vim.g.root_spec = { "cwd" }` in `lua/config/options.lua`.
   - `lua/plugins/lsp.lua` enforces `lsp.cwd_root` across `servers["*"]` **and** all configured servers so `nvim-lspconfig` runtime `root_dir` functions (e.g. `gopls`, `vtsls`, `nushell`) cannot bypass it.
   - Project-config-gated servers (`eslint`, `tailwindcss`) keep their default marker detection; `angularls` uses `lsp.cwd_root_if({ "angular.json", "nx.json" })` in `lua/plugins/lang/angular.lua`.

---

## Current Layout

```text
dot-config/nvim/
├── init.lua                     # Bootstraps lua/config/lazy.lua
├── stylua.toml                  # Lua formatting config
├── lazy-lock.json               # Pinned plugin revisions
├── lazyvim.json                 # LazyVim metadata (extras intentionally empty)
└── lua/
    ├── config/
    │   ├── lazy.lua             # Plugin manager, priority-ordered extras, dev path (~/GitHub), rocks=false, ui.border="rounded"
    │   ├── options.lua          # mouse="", title=true, winborder="rounded", bash shell pin, root_spec={"cwd"}, picker="telescope"
    │   ├── keymaps.lua          # Global non-plugin keymaps
    │   └── autocmds.lua         # Global non-language autocmds only (always use named augroups)
    ├── util/
    │   └── lsp.lua              # cwd_root(), cwd_root_if(markers), and standardized lang(cfg) builder
    └── plugins/
        ├── colorscheme.lua      # Transparent Catppuccin (catppuccin-nvim), FloaX-matching pink float borders, noice lsp_doc_border
        ├── lsp.lua              # Centralized cwd_root enforcement for all LSP servers
        ├── tersh.lua            # shawal-mbalire/tersh (dev=true, lazy=false, <leader>Tp/s/x)
        ├── tmux.lua             # vim-tmux-navigator (lazy-loaded on cmd/keys: <C-h/j/k/l/\>)
        └── lang/                # One file per language (deltas & non-extra languages only)
            ├── angular.lua      # angularls cwd_root_if({ "angular.json", "nx.json" })
            ├── cpp.lua          # clang-format (Mason + Conform) for c/cpp/objc/objcpp
            ├── dart.lua         # dartls custom init_options/settings (mason=false)
            ├── just.lua         # just-lsp, just formatter, just treesitter parser
            ├── mql.lua          # mq4/mq5/mqh filetypes, c/cpp TS aliases, indent/comment opts
            ├── nix.lua          # nix treesitter parser
            ├── python.lua       # .indie -> python filetype + pyright venv fallback (respects venv-selector)
            └── qml.lua          # qmlls (-E) + qmljs treesitter parser
```

---

## Adding or Updating a Language

Create or edit `lua/plugins/lang/<lang>.lua` using `lsp.lang`:

```lua
local lsp = require("util.lsp")

return lsp.lang({
  filetypes = { extension = { foo = "foo" } }, -- vim.filetype.add()
  ts_lang = { foo = "c" },                     -- { [filetype] = "treesitter_parser" }
  ft_opts = { foo = { tabstop = 4 } },         -- buffer-local opts via named FileType augroup
  servers = { foo_ls = {} },                   -- nvim-lspconfig opts.servers
  setup = {},                                  -- nvim-lspconfig opts.setup
  mason = {},                                  -- extra mason.nvim ensure_installed tools
  treesitter = {},                             -- extra parsers not already provided by extras
  formatters = { foo = { "foo_fmt" } },        -- conform.nvim formatters_by_ft
  linters = { foo = { "foo_lint" } },          -- nvim-lint linters_by_ft
  extra = {},                                  -- additional lazy.nvim plugin specs
})
```

---

## Verification Checklist

After modifying any config file, verify with:

```bash
# Format check
stylua --check .

# Headless startup + health checks
nvim --headless -c 'lua vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })' -c 'q!'
nvim --headless -c 'checkhealth lazyvim' -c 'lua for _, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do print(l) end' -c 'q!'
nvim --headless -c 'checkhealth lazy' -c 'lua for _, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do if l:find("⚠️") or l:find("❌") then print(l) end end' -c 'q!'
```
