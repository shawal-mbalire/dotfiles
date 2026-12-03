local lsp = require("util.lsp")

return lsp.lang({
  mason = { "clang-format" },
  formatters = {
    c = { "clang-format" },
    cpp = { "clang-format" },
    objc = { "clang-format" },
    objcpp = { "clang-format" },
  },
})
