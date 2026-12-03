local lsp = require("util.lsp")

local function detect_python_path(root_dir)
  local candidates = {}
  if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= "" then
    table.insert(candidates, vim.fs.joinpath(vim.env.VIRTUAL_ENV, "bin", "python"))
  end
  if root_dir and root_dir ~= "" then
    table.insert(candidates, vim.fs.joinpath(root_dir, ".venv", "bin", "python"))
    table.insert(candidates, vim.fs.joinpath(root_dir, "venv", "bin", "python"))
  end
  for _, py in ipairs(candidates) do
    if vim.fn.executable(py) == 1 then
      return py
    end
  end
  return nil
end

return lsp.lang({
  filetypes = {
    extension = {
      indie = "python",
    },
  },
  servers = {
    pyright = {
      before_init = function(_, config)
        if config._venv_selector then
          return
        end
        config.settings = config.settings or {}
        config.settings.python = config.settings.python or {}
        if config.settings.python.pythonPath then
          return
        end
        local python = detect_python_path(config.root_dir)
        if python then
          config.settings.python.pythonPath = python
        end
      end,
    },
  },
})
