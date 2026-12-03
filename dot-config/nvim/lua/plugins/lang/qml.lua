local lsp = require("util.lsp")

return lsp.lang({
  servers = {
    qmlls = {
      cmd = { "qmlls", "-E" },
    },
  },
  treesitter = { "qmljs" },
})
