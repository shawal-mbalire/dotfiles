local lsp = require("util.lsp")

return lsp.lang({
  servers = {
    just = {},
  },
  formatters = {
    just = { "just" },
  },
  treesitter = { "just" },
})
