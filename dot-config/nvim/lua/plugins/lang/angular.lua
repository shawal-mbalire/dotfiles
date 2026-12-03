local lsp = require("util.lsp")

return lsp.lang({
  servers = {
    angularls = {
      root_dir = lsp.cwd_root_if({ "angular.json", "nx.json" }),
    },
  },
})
