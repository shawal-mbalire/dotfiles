local M = {}

--- Always attach LSP servers using Neovim's current working directory.
function M.cwd_root(_, on_dir)
  on_dir(vim.fn.getcwd())
end

--- Attach at cwd only if at least one marker file/dir exists in cwd.
---@param markers string[]
function M.cwd_root_if(markers)
  return function(_, on_dir)
    local cwd = vim.fn.getcwd()
    for _, marker in ipairs(markers) do
      if vim.uv.fs_stat(vim.fs.joinpath(cwd, marker)) then
        on_dir(cwd)
        return
      end
    end
  end
end

--- Build standardized LazyVim specs for a single-file language module.
--- Only declare deltas on top of LazyVim's lang extras (or full specs for
--- languages without a LazyVim extra).
---@param cfg {
---  servers?: table<string, table>,
---  setup?: table<string, function>,
---  mason?: string[],
---  treesitter?: string[],
---  formatters?: table<string, string[]>,
---  linters?: table<string, string[]>,
---  filetypes?: table,                 -- passed to vim.filetype.add()
---  ts_lang?: table<string, string>,   -- { [filetype] = "treesitter_parser" }
---  ft_opts?: table<string, table>,    -- { [filetype] = { opt = value, ... } }
---  extra?: table[],
---}
function M.lang(cfg)
  -- Register filetypes, treesitter aliases, and buffer-local options immediately
  -- during plugin spec loading (before BufRead / VeryLazy).
  if cfg.filetypes then
    vim.filetype.add(cfg.filetypes)
  end

  if cfg.ts_lang then
    for ft, parser in pairs(cfg.ts_lang) do
      vim.treesitter.language.register(parser, ft)
    end
  end

  if cfg.ft_opts then
    for ft, opts in pairs(cfg.ft_opts) do
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("lang_ft_" .. ft, { clear = true }),
        pattern = ft,
        callback = function()
          for k, v in pairs(opts) do
            vim.opt_local[k] = v
          end
        end,
      })
    end
  end

  local specs = {}

  if cfg.servers or cfg.setup then
    local lsp_opts = {}
    if cfg.servers then
      lsp_opts.servers = cfg.servers
    end
    if cfg.setup then
      lsp_opts.setup = cfg.setup
    end
    table.insert(specs, {
      "neovim/nvim-lspconfig",
      opts = lsp_opts,
    })
  end

  if cfg.mason and #cfg.mason > 0 then
    table.insert(specs, {
      "mason-org/mason.nvim",
      opts = { ensure_installed = cfg.mason },
    })
  end

  if cfg.treesitter and #cfg.treesitter > 0 then
    table.insert(specs, {
      "nvim-treesitter/nvim-treesitter",
      opts = { ensure_installed = cfg.treesitter },
    })
  end

  if cfg.formatters then
    table.insert(specs, {
      "stevearc/conform.nvim",
      optional = true,
      opts = { formatters_by_ft = cfg.formatters },
    })
  end

  if cfg.linters then
    table.insert(specs, {
      "mfussenegger/nvim-lint",
      optional = true,
      opts = { linters_by_ft = cfg.linters },
    })
  end

  if cfg.extra then
    vim.list_extend(specs, cfg.extra)
  end

  return specs
end

return M
