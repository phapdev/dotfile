-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    -- Configure core features of AstroNvim
    features = {
      large_buf = { size = 1024 * 256, lines = 10000 }, -- set global limits for large files for disabling features like treesitter
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      diagnostics = { virtual_text = true, virtual_lines = false }, -- diagnostic settings on startup
      highlighturl = true, -- highlight URLs at start
      notifications = true, -- enable notifications at start
    },
    -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
    diagnostics = {
      virtual_text = true,
      underline = true,
    },
    -- passed to `vim.filetype.add`
    filetypes = {
      -- see `:h vim.filetype.add` for usage
      extension = {
        foo = "fooscript",
      },
      filename = {
        [".foorc"] = "fooscript",
      },
      pattern = {
        [".*/etc/foo/.*"] = "fooscript",
      },
    },
    -- vim options can be configured here
    options = {
      opt = { -- vim.opt.<key>
        relativenumber = true, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        spell = false, -- sets vim.opt.spell
        signcolumn = "yes", -- sets vim.opt.signcolumn to yes
        wrap = false, -- sets vim.opt.wrap
        clipboard = "unnamedplus", -- y/d/p dùng chung clipboard macOS, không còn lệch register
      },
      g = { -- vim.g.<key>
        -- configure global vim variables (vim.g)
        -- NOTE: `mapleader` and `maplocalleader` must be set in the AstroNvim opts or before `lazy.setup`
        -- This can be found in the `lua/lazy_setup.lua` file
      },
    },
    -- Mappings can be configured through AstroCore as well.
    -- NOTE: keycodes follow the casing in the vimdocs. For example, `<Leader>` must be capitalized
    mappings = {
      -- first key is the mode
      n = {
        -- ### System default ###
        -- navigate buffer tabs
        -- -- navigate buffer tabs
        -- ["]b"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        -- ["[b"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        --
        -- ### System default -  END ###
        -- second key is the lefthand side of the map
        -- save
        ["<D-s>"] = { "<cmd>w<CR>", desc = "Save file" },
        ["<D-a>"] = { "gg<S-v>G", desc = "Select all" },
        ["<C-a>"] = { "gg<S-v>G", desc = "Select all" },
        ["<D-v>"] = { '"+p', desc = "Paste from system clipboard" },

        ["<Tab>"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["<S-Tab>"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        ["<C-n>"] = { "<Cmd>Neotree toggle<CR>", desc = "Toggle Explorer" },

        -- mappings seen under group name "Buffer"
        ["<Leader>bd"] = {
          function()
            require("astroui.status.heirline").buffer_picker(
              function(bufnr) require("astrocore.buffer").close(bufnr) end
            )
          end,
          desc = "Close buffer from tabline",
        },

        -- mappings seen under group name "Buffer"
        ["<Leader>x"] = { function() require("astrocore.buffer").close() end, desc = "Close buffer" },
        ["<A-i>"] = { "<Cmd>ToggleTerm direction=float<CR>", desc = " ToggleTerm float " },
        ["<A-h>"] = { "<Cmd>ToggleTerm size=10 direction=horizontal<CR>", desc = "ToggleTerm horizontal" },
        ["<A-v>"] = { "<Cmd>ToggleTerm size=80 direction=vertical<CR>", desc = "ToggleTerm vertical split" },

        -- tables with just a `desc` key will be registered with which-key if it's installed
        -- this is useful for naming menus
        -- ["<Leader>b"] = { desc = "Buffers" },

        -- setting a mapping to false will disable it
        ["<C-S>"] = false,
        -- Tmux navigation
        ["<C-h>"] = { "<cmd> TmuxNavigateLeft<CR>", desc = "window left" },
        ["<C-l>"] = { "<cmd> TmuxNavigateRight<CR>", desc = "window right" },
        ["<C-j>"] = { "<cmd> TmuxNavigateDown<CR>", desc = "window down" },
      },
      -- NOTE: INSERT MODE
      i = {
        -- Cmd+V: paste từ clipboard macOS
        ["<D-v>"] = { "<C-r>+", desc = "Paste from system clipboard" },
      },
      -- NOTE: VISUAL MODE
      v = {
        -- save
        ["<D-s>"] = { "<cmd>w<CR>", desc = "Save file" },
        ["<D-a>"] = { "gg<S-v>G", desc = "Select all" },
        ["<C-a>"] = { "gg<S-v>G", desc = "Select all" },

        -- Clipboard: Cmd+C copy, Cmd+V paste, Cmd+X cut (system clipboard)
        ["<D-c>"] = { '"+y', desc = "Copy to system clipboard" },
        ["<D-x>"] = { '"+d', desc = "Cut to system clipboard" },
        ["<D-v>"] = { '"+p', desc = "Replace selection with system clipboard" },

        -- X: ở visual BLOCK (<C-v>) thì cut ra clipboard; visual thường giữ hành vi mặc định
        ["x"] = {
          function()
            local keys = vim.fn.mode() == "\22" and '"+d' or "x"
            vim.api.nvim_feedkeys(keys, "n", false)
          end,
          desc = "Cut (block -> system clipboard)",
        },
        ["<D>f"] = {
          function() vim.lsp.buf.format(require("astrolsp").format_opts) end,
          desc = "Format buffer",
        },
        -- -- Tmux navigation
        -- ["<C-h>"] = { "<cmd> TmuxNavigateLeft<CR>", desc = "window left" },
        -- ["<C-l>"] = { "<cmd> TmuxNavigateRight<CR>", desc = "window right" },
        -- ["<C-j>"] = { "<cmd> TmuxNavigateDown<CR>", desc = "window down" },
        -- ["<C-k>"] = { "<cmd> TmuxNavigateUp", desc = "window up" },
      },
      -- NOTE: TERMINAL MODE
      t = {
        ["<A-i>"] = { "<Cmd>ToggleTerm direction=float<CR>", desc = " ToggleTerm float " },
        ["<A-h>"] = { "<Cmd>ToggleTerm size=10 direction=horizontal<CR>", desc = "ToggleTerm horizontal" },
        ["<A-v>"] = { " <Cmd>ToggleTerm size=80 direction=vertical<CR> ", desc = "ToggleTerm vertical split" },

        -- -- NOTE:  Tmux navigation
        -- ["<C-h>"] = { "<cmd> TmuxNavigateLeft<CR>", desc = "window left" },
        -- ["<C-l>"] = { "<cmd> TmuxNavigateRight<CR>", desc = "window right" },
        -- ["<C-j>"] = { "<cmd> TmuxNavigateDown<CR>", desc = "window down" },
        -- ["<C-k>"] = { "<cmd> TmuxNavigateUp", desc = "window up" },
      },
    },
  },
}
