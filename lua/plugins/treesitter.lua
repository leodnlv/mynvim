return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")

    ts.install({
      "lua",
      "javascript",
      "typescript",
      "vue",
      "go",
      "gomod",
      "gosum",
      "markdown",
      "markdown_inline",
    })

    local available = {}
    for _, lang in ipairs(ts.get_available()) do
      available[lang] = true
    end

    local function enable(buf, lang)
      if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
        return
      end
      vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter_setup", { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang or not available[lang] then
          return
        end
        if vim.list_contains(ts.get_installed(), lang) then
          enable(args.buf, lang)
        else
          ts.install({ lang }):await(function()
            enable(args.buf, lang)
          end)
        end
      end,
    })
  end,
}
