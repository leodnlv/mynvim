return {
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "ts_ls",
          "vue_ls",
          "gopls",
        },
        automatic_enable = {
          exclude = { "stylua" },
        },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
      })

      vim.lsp.config("vue_ls", {
        capabilities = capabilities,
      })

      vim.lsp.config("gopls", {
        capabilities = capabilities,
        settings = {
          gopls = {
            staticcheck = true,
          },
        },
      })

      vim.lsp.config("helm_ls", {
        settings = {
          ["helm-ls"] = {
            yamlls = {
              enabled = true,
              path = "yaml-language-server",
            },
          },
        },
      })

      vim.lsp.config("yamlls", {
        on_attach = function(client, bufnr)
          if client.config.name == "yamlls" and vim.bo.filetype == "helm" then
            vim.lsp.buf_detach_client(bufnr, client.id)
          end
        end,
      })

      vim.lsp.config("eslint", {
        capabilities = capabilities,
        -- Root at the package that owns the ESLint config so the server resolves that
        -- package's eslint, not one hoisted to the monorepo/lockfile root.
        root_dir = function(bufnr, on_dir)
          local root = vim.fs.root(bufnr, {
            "eslint.config.js",
            "eslint.config.mjs",
            "eslint.config.cjs",
            "eslint.config.ts",
            "eslint.config.mts",
            "eslint.config.cts",
          })
          if root then
            on_dir(root)
          end
        end,
        settings = {
          experimental = { useFlatConfig = true },
        },
      })

      vim.lsp.config("ts_ls", {
        init_options = {
          plugins = {
            {
              name = "@vue/typescript-plugin",
              location = "/Users/leoniddanilov/.nvm/versions/node/v20.18.0/lib/node_modules/@vue/typescript-plugin",
              languages = { "javascript", "typescript", "vue" },
            },
          },
        },
        filetypes = {
          "javascript",
          "typescript",
          "vue",
          "typescriptreact",
        },
      })
    end,
  },
  {
    "nvimtools/none-ls.nvim",
    dependencies = {
      "nvimtools/none-ls-extras.nvim",
    },
    config = function()
      local null_ls = require("null-ls")

      null_ls.setup({
        sources = {
          null_ls.builtins.formatting.stylua,
          null_ls.builtins.formatting.prettier,
          null_ls.builtins.completion.spell,

          -- requires none-ls-extras.nvim
          -- Disabling none-ls eslint in favor of lsp
          -- require("none-ls.diagnostics.eslint"),
          -- require("none-ls.code_actions.eslint"),
        },
      })
    end,
  },
  {
    "jay-babu/mason-null-ls.nvim",
    config = function()
      require("mason-null-ls").setup({
        automatic_installation = {
          "stylua",
          "prettier",
        },
        ensure_installed = {
          "stylua",
          "prettier",
        },
      })
    end,
  },
}
