local lsp = require("util.lsp")

local mql_opts = {
  commentstring = "// %s",
  tabstop = 4,
  shiftwidth = 4,
}

return lsp.lang({
  filetypes = {
    extension = {
      mq5 = "mql5",
      mq4 = "mql4",
      mqh = function(_, bufnr)
        local first_line = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
        if first_line:match("^%s*//%s*mql4") then
          return "mql4"
        end
        return "mql5"
      end,
    },
  },
  ts_lang = {
    mql5 = "cpp",
    mql4 = "c",
  },
  ft_opts = {
    mql5 = mql_opts,
    mql4 = mql_opts,
  },
})
