-- Frontend (TS/JS/React/Tailwind/CSS/HTML/JSON) + Python: LSP servers, lint and format tools
-- Lists are merged with list_insert_unique so other plugin files (rust.lua, AstroNvim) are not overwritten.
return {
  {
    "AstroNvim/astrolsp",
    opts = function(_, opts)
      opts.servers = require("astrocore").list_insert_unique(opts.servers or {}, {
        "vtsls", -- TypeScript / JavaScript / TSX / JSX
        "eslint", -- project ESLint diagnostics (lint)
        "tailwindcss", -- Tailwind class completion
        "html",
        "cssls",
        "jsonls",
        "pylsp", -- Python
        "lua_ls", -- Lua (this config)
        "taplo", -- TOML (Cargo.toml, pyproject.toml)
      })
      opts.formatting = opts.formatting or {}
      opts.formatting.disabled = require("astrocore").list_insert_unique(opts.formatting.disabled or {}, {
        "vtsls", -- formatting handled by prettier (none-ls)
        "eslint",
        "html",
        "cssls",
        "jsonls",
      })
      return opts
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = function(_, opts)
      opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed or {}, {
        "vtsls",
        "eslint-lsp",
        "tailwindcss-language-server",
        "html-lsp",
        "css-lsp",
        "json-lsp",
        "python-lsp-server",
        "lua-language-server",
        "taplo",
        "prettier",
      })
      return opts
    end,
  },
  {
    "nvimtools/none-ls.nvim",
    opts = function(_, opts)
      local null_ls = require "null-ls"
      opts.sources = require("astrocore").list_insert_unique(opts.sources or {}, {
        null_ls.builtins.formatting.prettier.with {
          filetypes = {
            "javascript", "javascriptreact", "typescript", "typescriptreact",
            "json", "jsonc", "css", "scss", "html", "markdown", "yaml",
          },
        },
      })
      return opts
    end,
  },
}
