local lsp = require("util.lsp")

-- Servers whose built-in root_dir checks for project-specific config files;
-- attaching unconditionally at cwd would activate them in unrelated projects.
local keep_default_root = {
  eslint = true,
  tailwindcss = true,
}

return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      opts.servers["*"] = vim.tbl_deep_extend("force", opts.servers["*"] or {}, {
        root_dir = lsp.cwd_root,
      })

      -- Enforce cwd_root on all configured servers so nvim-lspconfig runtime
      -- root_dir functions (e.g. gopls, vtsls, nushell) do not override "*".
      -- Per-language files in lua/plugins/lang/ run after this and may override.
      for name, server in pairs(opts.servers) do
        if name ~= "*" and not keep_default_root[name] and type(server) == "table" and server.enabled ~= false then
          server.root_dir = server.root_dir or lsp.cwd_root
        end
      end
    end,
  },
}
