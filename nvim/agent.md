# agent.md — Khôi phục & cài đặt cấu hình Neovim (AstroNvim) của phap

> File này dành cho AI agent. Khi mất dữ liệu hoặc đổi thiết bị, đọc toàn bộ file này và thực hiện theo đúng thứ tự để dựng lại **giống hệt** cấu hình hiện tại.
> Mọi nội dung file cấu hình được nhúng nguyên văn ở phần **Phụ lục** cuối file. Nếu có xung đột, ưu tiên phần Phụ lục.

## 0. Thông tin nền

| Mục              | Giá trị                                                                        |
| ---------------- | ------------------------------------------------------------------------------ |
| Hệ điều hành gốc | macOS (Darwin 27.x, chip Apple M4)                                             |
| Shell            | zsh                                                                            |
| Neovim           | >= 0.11 (theo lịch sử commit)                                                  |
| Distro           | AstroNvim **v6** (`version = "^6"`)                                            |
| Plugin manager   | lazy.nvim (bootstrap tự động trong `init.lua`)                                 |
| Leader           | `<Space>` (`mapleader = " "`), localleader `,`                                 |
| Colorscheme      | `catppuccin` (fallback install: `habamax`)                                     |
| Terminal         | kitty (có transparency), tmux (dùng `vim-tmux-navigator`)                      |
| Font             | Nerd Font (bắt buộc để icon hiển thị; `icons_enabled = true`)                  |
| Git repo         | `~/.config/nvim` (branch `phapdev`, remote do người dùng quản lý)              |
| Dashboard        | snacks.nvim, header ASCII có chữ "github:phapdev" (xem `lua/plugins/user.lua`) |

## 1. Điều kiện tiên quyết (cài trước khi khôi phục)

1. **Xcode Command Line Tools**: `xcode-select --install`
2. **Homebrew** (nếu chưa có) rồi cài:
   ```sh
   brew install neovim git ripgrep fd make unzip curl gcc tree-sitter
   brew install --cask kitty font-jetbrains-mono-nerd-font   # hoặc một Nerd Font bất kỳ
   brew install tmux
   ```
3. **Rust toolchain** (cần cho `rustaceanvim` và `rustowl` build bằng `cargo`):
   ```sh
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   ```
4. **Node.js** (khuyến nghị, một số LSP của Mason cần): `brew install node`
5. Kiểm tra: `nvim --version | head -1` phải >= 0.11.

## 2. Quy trình khôi phục (thực hiện theo thứ tự)

### Bước 2.1 — Sao lưu cấu hình hiện có (nếu có)

```sh
[ -d ~/.config/nvim ]              && mv ~/.config/nvim ~/.config/nvim.bak
[ -d ~/.local/share/nvim ]         && mv ~/.local/share/nvim ~/.local/share/nvim.bak
[ -d ~/.local/state/nvim ]         && mv ~/.local/state/nvim ~/.local/state/nvim.bak
[ -d ~/.cache/nvim ]               && mv ~/.cache/nvim ~/.cache/nvim.bak
```

### Bước 2.2 — Lấy cấu hình

- **Cách ưu tiên:** clone từ remote git của người dùng (branch `phapdev`, commit mới nhất):
  ```sh
  git clone -b phapdev <REMOTE_URL> ~/.config/nvim
  ```
- **Cách dự phòng:** nếu không có remote, tạo cấu trúc file theo mục **Phụ lục** (mỗi mục là một file, đúng đường dẫn, đúng nội dung).

> Lưu ý: tại thời điểm tạo file này, working tree có một số thay đổi **chưa commit** (`lua/lazy_setup.lua`, `lua/plugins/astrocore.lua`, `lua/plugins/user.lua`, và các file mới `render-markdown.lua`, `rust.lua`, `tmux.lua`). Nội dung trong Phụ lục là trạng thái **working tree** mới nhất, nên dùng nó làm chuẩn. `lazy-lock.json` cố ý KHÔNG có trong repo (đã bỏ khỏi git và ghi vào `.gitignore`): plugin luôn lấy bản mới nhất, không ghim phiên bản.

### Bước 2.3 — Đối chiếu các file bắt buộc

Đảm bảo tồn tại đủ các file sau (xem Phụ lục để có nội dung):

```
init.lua
lua/lazy_setup.lua
lua/community.lua
lua/polish.lua
lua/plugins/astrocore.lua
lua/plugins/astrolsp.lua
lua/plugins/astroui.lua
lua/plugins/mason.lua
lua/plugins/frontend.lua
lua/plugins/none-ls.lua
lua/plugins/render-markdown.lua
lua/plugins/rust.lua
lua/plugins/tmux.lua
lua/plugins/treesitter.lua
lua/plugins/user.lua
.stylua.toml
.luarc.json
.neoconf.json
selene.toml
neovim.yml
```

### Bước 2.4 — Cài plugin đúng phiên bản đã khóa

1. Mở nvim lần đầu: `nvim` (lazy.nvim tự clone vào `~/.local/share/nvim/lazy/`).
2. Trong nvim chạy `:Lazy sync` để cài plugin theo bản mới nhất (không ghim phiên bản; `lazy-lock.json` không được quản lý bằng git).
3. Thoát và mở lại nvim.

### Bước 2.5 — Cài LSP, formatter, debugger qua Mason

Chạy một lần để cài toàn bộ tool khai báo trong `frontend.lua` và `rust.lua`:

```
:MasonToolsInstallSync
```

Các LSP được bật trong `lua/plugins/frontend.lua`: `vtsls`, `eslint`, `tailwindcss`, `html`, `cssls`, `jsonls`, `pylsp`, `taplo`, `lua_ls`, `rust-analyzer` (rustaceanvim). Formatter: `prettier` qua none-ls, format khi lưu.

**Dự án frontend cần có trong `node_modules`:** `eslint` (và config của nó) và `prettier`. Nếu thiếu, LSP `eslint` không báo lỗi lint và prettier không format; đây là hành vi đúng, không phải lỗi config.
Trong nvim: `:Mason` rồi kiểm tra các gói sau đã có (được cài tự động bởi `mason-tool-installer` trong `rust.lua`, và bởi AstroNvim):

- `rust-analyzer` (từ `rust.lua`)
- `lua-language-server` (AstroNvim mặc định)
- các gói khác do AstroNvim/community yêu cầu (nếu có lỗi thiếu, cài thủ công).

Cài thủ công nếu thiếu: `:MasonInstall rust-analyzer lua-language-server stylua vtsls eslint-lsp prettier`

Các công cụ ngoài Mason cần có trên máy: `brew install fd ripgrep` (Snacks explorer/picker cần `fd`, `rg`).

### Bước 2.6 — Cài parser Treesitter

Trong nvim: `:TSInstall lua vim vimdoc markdown markdown_inline rust toml json javascript typescript tsx html css bash` (AstroNvim tự cài nhiều parser khi mở file; lệnh này để chắc chắn).

### Bước 2.7 — Kiểm tra sức khỏe

- `:checkhealth` — không được có lỗi (ERROR) ở mục lazy, mason, nvim-treesitter, provider.
- `:Lazy` — không có plugin lỗi; các plugin AstroNvim/community/tự cài phải hiện đầy đủ, không có lỗi.
- Mở một file `.rs`, `.lua`, `.md`: phải có syntax highlight, LSP attach (`:LspInfo`), và render markdown.

### Bước 2.8 — Cấu hình tmux (nếu dùng tmux)

- Plugin `vim-tmux-navigator` (`lua/plugins/tmux.lua`) yêu cầu file `~/.config/tmux/tmux.conf` (hoặc `~/.tmux.conf`) có plugin/keybind tương ứng. Cấu hình tmux nằm NGOÀI repo này (thư mục `../tmux/tmux.conf`), cần khôi phục riêng.
- Thông tin các phím `<C-h/j/k/l>` đã được map vào tmux navigation trong `astrocore.lua`.

## 3. Các thay đổi/cấu hình quan trọng cần giữ nguyên

| Mục                 | Nội dung                                                                                                                                                                          | File                                    |
| ------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------- |
| Bootstrap lazy.nvim | Tự clone khi chưa có                                                                                                                                                              | `init.lua`                              |
| Distro              | AstroNvim `^6`, import `astronvim.plugins`                                                                                                                                        | `lua/lazy_setup.lua`                    |
| Community pack      | **Đang tắt** (`if true then return {} end`)                                                                                                                                       | `lua/community.lua`                     |
| Các file tắt        | `polish.lua`, `astrolsp.lua`, `mason.lua`, `none-ls.lua`, `treesitter.lua` đều có `if true then return {} end` ở dòng đầu — **đây là chủ đích**, không bật lại trừ khi có yêu cầu | `lua/plugins/*.lua`                     |
| Format on save      | Bật toàn cục (`format_on_save.enabled = true`), timeout 1000ms                                                                                                                    | `astrolsp.lua` (đang tắt file)          |
| Options             | `relativenumber`, `number`, `signcolumn=yes`, `wrap=false`, `spell=false`                                                                                                         | `astrocore.lua`                         |
| Features            | autopairs, cmp, notifications, highlighturl bật; large_buf 256KB/10000 dòng                                                                                                       | `astrocore.lua`                         |
| Diagnostics         | virtual_text bật, underline bật                                                                                                                                                   | `astrocore.lua`                         |
| Transparency        | Commit lịch sử ghi có "add transparence" (cấu hình cụ thể nằm ở kitty/colorscheme, không nằm trong repo này)                                                                      | —                                       |
| Frontend & Python   | LSP + lint + format: `vtsls`, `eslint`, `tailwindcss`, `html`, `cssls`, `jsonls`, `pylsp`, `taplo`, `lua_ls`; prettier qua none-ls                                                | `lua/plugins/frontend.lua`              |
| Rust                | `rustaceanvim` ^5, `rustowl` (build `cargo install rustowl`), rust-analyzer qua Mason                                                                                             | `lua/plugins/rust.lua`                  |
| Tmux navigation     | `vim-tmux-navigator`, phím `<C-h/j/k/l>`, `<C-\>`                                                                                                                                 | `lua/plugins/tmux.lua`, `astrocore.lua` |
| Markdown render     | `render-markdown.nvim` (dùng nvim-web-devicons; **không** dùng mini.nvim vì lỗi trên Neovim 0.12)                                                                                 | `lua/plugins/render-markdown.lua`       |
| Dashboard           | snacks.nvim, header ASCII tùy chỉnh                                                                                                                                               | `lua/plugins/user.lua`                  |
| Autopairs rule      | Thêm rule `$` cho tex/latex; tắt `a` trong `.vim`                                                                                                                                 | `lua/plugins/user.lua`                  |
| LuaSnip             | Extend `javascriptreact` từ `javascript`                                                                                                                                          | `lua/plugins/user.lua`                  |
| Plugin bị tắt       | `max397574/better-escape.nvim` (`enabled = false`)                                                                                                                                | `lua/plugins/user.lua`                  |

## 4. Phím tắt tùy chỉnh (tóm tắt)

**Normal mode**

- `<D-s>` / `<C-s>`: lưu file (`<D-s>` là Cmd+S trên macOS)
- `<D-a>` / `<C-a>`: chọn tất cả
- `<Tab>` / `<S-Tab>`: buffer kế tiếp / trước
- `<C-n>`: bật/tắt Neo-tree
- `<Leader>x`: đóng buffer hiện tại
- `<Leader>bd`: chọn buffer để đóng từ tabline
- `<A-i>`: ToggleTerm float; `<A-h>`: terminal ngang; `<A-v>`: terminal dọc
- `<C-h/j/k/l>`: di chuyển giữa split/tmux pane
- `<C-S>`: đã bị vô hiệu hóa (`false`)
- `gD`: declaration (LSP)
- `<Leader>uY`: bật/tắt semantic tokens (buffer)

**Visual mode**

- `<D-s>`, `<D-a>`, `<C-a>`: như normal
- `<D>f`: format buffer (**xem mục 6, đây có thể là lỗi gõ**)

**Terminal mode**

- `<A-i>`, `<A-h>`, `<A-v>`: như normal

## 5. Quy tắc cho AI agent khi chỉnh sửa cấu hình này

1. Trước khi sửa, đọc file đích và các file liên quan; không đoán nội dung.
2. Không bật lại file đang có `if true then return {} end` trừ khi người dùng yêu cầu rõ.
3. Không ghim phiên bản plugin: `lazy-lock.json` đã bị bỏ khỏi git. Dùng `:Lazy sync` hoặc `:Lazy update` khi người dùng yêu cầu.
4. Khi đổi cấu hình plugin, kiểm tra lại bằng `:Lazy` rồi báo người dùng nếu có lỗi.
5. Giữ format Lua theo `.stylua.toml` (indent 2 space, column 120, double quote).
6. Các file dùng `require "..."` không ngoặc cũng là chủ đích theo style AstroNvim; không "sửa" hàng loạt.
7. Commit khi người dùng yêu cầu, không tự push.

## 6. Các vấn đề đã biết (chưa sửa — để người dùng quyết định)

1. **`lua/plugins/astrocore.lua`, mapping visual `["<D>f"]`**: có vẻ là lỗi gõ (có thể muốn `<D-f>` hoặc `<Leader>f`). Hiện tại không có tác dụng như mong đợi.
2. **`lua/plugins/astrocore.lua`, mapping normal `<C-a>`** và **`<D-a>`** đều là "select all"; `<C-a>` có thể xung đột với tăng số của Vim (`CTRL-A`).
3. **`lua/plugins/astrocore.lua`**: khai báo `["<Tab>"]` trong normal mode ghi đè hành vi nhảy mặc định; kiểm tra nếu snippet/cmp cần `<Tab>`.
4. **`lua/plugins/rust.lua`**: `rustowl` dùng `build = "cargo install rustowl"`, cần Rust toolchain trước; nếu không có sẽ lỗi khi `:Lazy sync`.
5. **`lua/plugins/user.lua`**: có một dòng header dashboard bị comment (`-- " ░███  ..."`), giữ nguyên.
6. **Đã kiểm tra bằng headless** (xem mục 8): mở TSX/TS/JS/JSON/CSS/HTML/Lua/YAML/TOML/Python/Rust/Markdown không còn lỗi, LSP attach đúng, format khi lưu hoạt động.
7. **Parser Treesitter chưa cài**: LaTeX, Vue, Svelte, Typst, Norg, SCSS. Cài khi cần bằng `:TSInstall <lang>`.
8. **Phiên bản plugin không cố định**: plugin có thể cập nhật làm lỗi cấu hình trong tương lai (đây là lựa chọn có chủ đích của người dùng). Nếu lỗi sau khi `:Lazy sync`, kiểm tra changelog plugin đó và sửa config tương ứng.
9. **Cấu hình tmux và kitty nằm ngoài repo này** (`../tmux/tmux.conf`, `../com.tolaria.app/`, và cấu hình kitty). Cần khôi phục riêng nếu đổi máy.

## 7. Kiểm tra hoàn tất (checklist cho agent)

- [ ] Đã cài đủ điều kiện tiên quyết (mục 1).
- [ ] Đã sao lưu cấu hình cũ (nếu có).
- [ ] Đã có đủ file theo mục 2.3.
- [ ] `:Lazy sync` chạy không lỗi.
- [ ] `:Mason` có `rust-analyzer`, `lua-language-server`, `stylua`.
- [ ] `:checkhealth` không có ERROR nghiêm trọng.
- [ ] Mở `.rs` có LSP, mở `.md` có render, `<C-n>` mở Neo-tree.
- [ ] Phím `<D-s>`/`<Leader>x`/`<A-i>` hoạt động.
- [ ] `:MasonToolsInstallSync` không lỗi.
- [ ] Mở `.tsx`: có `vtsls` + `eslint`; lưu file tự format bằng prettier.
- [ ] Mở `.py`: có `pylsp`; mở `Cargo.toml`: có `taplo`.
- [ ] Đã khôi phục cấu hình tmux và kitty (ngoài repo này).

## 8. Kết quả kiểm thử đã thực hiện (Neovim v0.12.2, headless)

| File                                 | LSP attach                      | Ghi chú                              |
| ------------------------------------ | ------------------------------- | ------------------------------------ |
| `.tsx`                               | vtsls, eslint, null-ls          | Bắt được lỗi TS và lint (unused var) |
| `.ts`                                | vtsls, eslint, null-ls          | Bắt được lỗi kiểu                    |
| `.js`                                | vtsls, eslint, null-ls          | Bắt được lỗi biến không định nghĩa   |
| `.py`                                | pylsp                           | Bắt lỗi import/style                 |
| `.rs`                                | rust-analyzer                   | Bắt lỗi kiểu                         |
| `.md`                                | null-ls                         | Không lỗi                            |
| `.json` / `.css` / `.html` / `.yaml` | jsonls / cssls / html / null-ls | Không lỗi                            |
| `.lua`                               | lua_ls, null-ls                 | Không lỗi                            |
| `.toml`                              | taplo                           | Không lỗi                            |

Format khi lưu (prettier) đã được kiểm tra với `.tsx` và `.js`. Lỗi `E5108 Invalid highlight name 'MiniIconsOrange'` đã được sửa bằng cách bỏ mini.nvim khỏi render-markdown.

---

---

# Phụ lục — Nội dung nguyên văn các file cấu hình

Mỗi mục là một file. Đường dẫn tương đối với `~/.config/nvim/`. Tạo đúng đường dẫn và đúng nội dung (kể cả dòng trống).

## `init.lua`

```lua
-- This file simply bootstraps the installation of Lazy.nvim and then calls other files for execution
-- This file doesn't necessarily need to be touched, BE CAUTIOUS editing this file and proceed at your own risk.
local lazypath = vim.env.LAZY or vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not (vim.env.LAZY or (vim.uv or vim.loop).fs_stat(lazypath)) then
  -- stylua: ignore
  local result = vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
  if vim.v.shell_error ~= 0 then
    -- stylua: ignore
    vim.api.nvim_echo({ { ("Error cloning lazy.nvim:\n%s\n"):format(result), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
    vim.fn.getchar()
    vim.cmd.quit()
  end
end

vim.opt.rtp:prepend(lazypath)

-- validate that lazy is available
if not pcall(require, "lazy") then
  -- stylua: ignore
  vim.api.nvim_echo({ { ("Unable to load lazy from: %s\n"):format(lazypath), "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
  vim.fn.getchar()
  vim.cmd.quit()
end

require "lazy_setup"
require "polish"
```

## `lua/lazy_setup.lua`

```lua
require("lazy").setup({
  {
    "AstroNvim/AstroNvim",
    version = "^6", -- Remove version tracking to elect for nightly AstroNvim
    import = "astronvim.plugins",
    opts = { -- AstroNvim options must be set here with the `import` key
      mapleader = " ", -- This ensures the leader key must be configured before Lazy is set up
      maplocalleader = ",", -- This ensures the localleader key must be configured before Lazy is set up
      icons_enabled = true, -- Set to false to disable icons (if no Nerd Font is available)
      pin_plugins = nil, -- Default will pin plugins when tracking `version` of AstroNvim, set to true/false to override
      update_notifications = true, -- Enable/disable notification about running `:Lazy update` twice to update pinned plugins
    },
  },
  { import = "community" },
  { import = "plugins" },
} --[[@as LazySpec]], {
  -- Configure any other `lazy.nvim` configuration options here
  install = { colorscheme = { "catppuccin", "habamax" } },
  ui = { backdrop = 100 },
  performance = {
    rtp = {
      -- disable some rtp plugins, add more to your liking
      disabled_plugins = {
        "gzip",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "zipPlugin",
      },
    },
  },
} --[[@as LazyConfig]])
```

## `lua/community.lua`

```lua
if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroCommunity: import any community modules here
-- We import this file in `lazy_setup.lua` before the `plugins/` folder.
-- This guarantees that the specs are processed before any user plugins.

---@type LazySpec
return {
  "AstroNvim/astrocommunity",
  { import = "astrocommunity.pack.lua" },
  -- import/override with your plugins folder
}
```

## `lua/polish.lua`

```lua
if true then return end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here
```

## `lua/plugins/astrocore.lua`

```lua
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
      -- NOTE: VISUAL MODE
      v = {
        -- save
        ["<D-s>"] = { "<cmd>w<CR>", desc = "Save file" },
        ["<D-a>"] = { "gg<S-v>G", desc = "Select all" },
        ["<C-a>"] = { "gg<S-v>G", desc = "Select all" },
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
```

## `lua/plugins/astrolsp.lua`

```lua
if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroLSP allows you to customize the features in AstroNvim's LSP configuration engine
-- Configuration documentation can be found with `:h astrolsp`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    -- Configuration table of features provided by AstroLSP
    features = {
      codelens = true, -- enable/disable codelens refresh on start
      inlay_hints = false, -- enable/disable inlay hints on start
      semantic_tokens = true, -- enable/disable semantic token highlighting
    },
    -- customize lsp formatting options
    formatting = {
      -- control auto formatting on save
      format_on_save = {
        enabled = true, -- enable or disable format on save globally
        allow_filetypes = { -- enable format on save for specified filetypes only
          -- "go",
        },
        ignore_filetypes = { -- disable format on save for specified filetypes
          -- "python",
        },
      },
      disabled = { -- disable formatting capabilities for the listed language servers
        -- disable lua_ls formatting capability if you want to use StyLua to format your lua code
        -- "lua_ls",
      },
      timeout_ms = 1000, -- default format timeout
      -- filter = function(client) -- fully override the default formatting function
      --   return true
      -- end
    },
    -- enable servers that you already have installed without mason
    servers = {
      -- "pyright"
    },
    -- customize language server configuration passed to `vim.lsp.config`
    -- client specific configuration can also go in `lsp/` in your configuration root (see `:h lsp-config`)
    config = {
      -- ["*"] = { capabilities = {} }, -- modify default LSP client settings such as capabilities
    },
    -- customize how language servers are attached
    handlers = {
      -- a function with the key `*` modifies the default handler, functions takes the server name as the parameter
      -- ["*"] = function(server) vim.lsp.enable(server) end

      -- the key is the server that is being setup with `vim.lsp.config`
      -- rust_analyzer = false, -- setting a handler to false will disable the set up of that language server
    },
    -- Configure buffer local auto commands to add when attaching a language server
    autocmds = {
      -- first key is the `augroup` to add the auto commands to (:h augroup)
      lsp_codelens_refresh = {
        -- Optional condition to create/delete auto command group
        -- can either be a string of a client capability or a function of `fun(client, bufnr): boolean`
        -- condition will be resolved for each client on each execution and if it ever fails for all clients,
        -- the auto commands will be deleted for that buffer
        cond = "textDocument/codeLens",
        -- cond = function(client, bufnr) return client.name == "lua_ls" end,
        -- list of auto commands to set
        {
          -- events to trigger
          event = { "InsertLeave", "BufEnter" },
          -- the rest of the autocmd options (:h nvim_create_autocmd)
          desc = "Refresh codelens (buffer)",
          callback = function(args)
            if require("astrolsp").config.features.codelens then vim.lsp.codelens.enable(true, { bufnr = args.buf }) end
          end,
        },
      },
    },
    -- mappings to be set up on attaching of a language server
    mappings = {
      n = {
        -- a `cond` key can provided as the string of a server capability to be required to attach, or a function with `client` and `bufnr` parameters from the `on_attach` that returns a boolean
        gD = {
          function() vim.lsp.buf.declaration() end,
          desc = "Declaration of current symbol",
          cond = "textDocument/declaration",
        },
        ["<Leader>uY"] = {
          function() require("astrolsp.toggles").buffer_semantic_tokens() end,
          desc = "Toggle LSP semantic highlight (buffer)",
          cond = function(client)
            return client:supports_method "textDocument/semanticTokens/full" and vim.lsp.semantic_tokens ~= nil
          end,
        },
      },
    },
    -- A custom `on_attach` function to be run after the default `on_attach` function
    -- takes two parameters `client` and `bufnr`  (`:h lsp-attach`)
    on_attach = function(client, bufnr)
      -- this would disable semanticTokensProvider for all clients
      -- client.server_capabilities.semanticTokensProvider = nil
    end,
  },
}
```

## `lua/plugins/astroui.lua`

```lua
-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroUI provides the basis for configuring the AstroNvim User Interface
-- Configuration documentation can be found with `:h astroui`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astroui",
  ---@type AstroUIOpts
  opts = {
    -- change colorscheme
    colorscheme = "catppuccin",
    -- AstroUI allows you to easily modify highlight groups easily for any and all colorschemes
    -- highlights = {
    --   init = { -- this table overrides highlights in all themes
    --     -- Normal = { bg = "#000000" },
    --   },
    --   astrodark = { -- a table of overrides/changes when applying the astrotheme theme
    --     -- Normal = { bg = "#000000" },
    --   },
    -- },
    -- -- Icons can be configured throughout the interface
    -- icons = {
    --   -- configure the loading of the lsp in the status line
    --   LSPLoading1 = "⠋",
    --   LSPLoading2 = "⠙",
    --   LSPLoading3 = "⠹",
    --   LSPLoading4 = "⠸",
    --   LSPLoading5 = "⠼",
    --   LSPLoading6 = "⠴",
    --   LSPLoading7 = "⠦",
    --   LSPLoading8 = "⠧",
    --   LSPLoading9 = "⠇",
    --   LSPLoading10 = "⠏",
    -- },
  },
}
```

## `lua/plugins/mason.lua`

```lua
if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- Customize Mason

---@type LazySpec
return {
  -- use mason-tool-installer for automatically installing Mason packages
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    -- overrides `require("mason-tool-installer").setup(...)`
    opts = {
      -- Make sure to use the names found in `:Mason`
      ensure_installed = {
        -- install language servers
        "lua-language-server",

        -- install formatters
        "stylua",

        -- install debuggers
        "debugpy",

        -- install any other package
        "tree-sitter-cli",
      },
    },
  },
}
```

## `lua/plugins/none-ls.lua`

```lua
if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- Customize None-ls sources

---@type LazySpec
return {
  "nvimtools/none-ls.nvim",
  opts = function(_, opts)
    -- opts variable is the default configuration table for the setup function call
    -- local null_ls = require "null-ls"

    -- Check supported formatters and linters
    -- https://github.com/nvimtools/none-ls.nvim/tree/main/lua/null-ls/builtins/formatting
    -- https://github.com/nvimtools/none-ls.nvim/tree/main/lua/null-ls/builtins/diagnostics

    -- Only insert new sources, do not replace the existing ones
    -- (If you wish to replace, use `opts.sources = {}` instead of the `list_insert_unique` function)
    opts.sources = require("astrocore").list_insert_unique(opts.sources, {
      -- Set a formatter
      -- null_ls.builtins.formatting.stylua,
      -- null_ls.builtins.formatting.prettier,
    })
  end,
}
```

## `lua/plugins/render-markdown.lua`

```lua
return {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" }, -- mini.nvim removed: its mini.icons errors on nvim 0.12
  -- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.icons' },        -- if you use standalone mini plugins
  -- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' }, -- if you prefer nvim-web-devicons
  ---@module 'render-markdown'
  ---@type render.md.UserConfig
  opts = {},
}
```

## `lua/plugins/rust.lua`

```lua
return {
  {
    "mrcjkb/rustaceanvim", -- add lsp plugin
    version = "^5",
    lazy = false, -- This plugin is already lazy
    opts = function(_, opts)
      local astrolsp_avail, astrolsp = pcall(require, "astrolsp")
      -- local astrolsp_opts = (astrolsp_avail and astrolsp.lsp_opts "rust_analyzer") or {}
      local astrolsp_opts = (astrolsp_avail and astrolsp.lsp_setup "rust_analyzer") or {}
      local server = {
        ---@type table | (fun(project_root:string|nil, default_settings: table|nil):table) -- The rust-analyzer settings or a function that creates them.
        settings = function(project_root, default_settings)
          local astrolsp_settings = astrolsp_opts.settings or {}

          local merge_table = require("astrocore").extend_tbl(default_settings or {}, astrolsp_settings)
          local ra = require "rustaceanvim.config.server"
          -- load_rust_analyzer_settings merges any found settings with the passed in default settings table and then returns that table
          return ra.load_rust_analyzer_settings(project_root, {
            settings_file_pattern = "rust-analyzer.json",
            default_settings = merge_table,
          })
        end,
      }
      return { server = require("astrocore").extend_tbl(astrolsp_opts, server) }
    end,
    -- configure `rustaceanvim` by setting the `vim.g.rustaceanvim` variable
    config = function(_, opts) vim.g.rustaceanvim = require("astrocore").extend_tbl(opts, vim.g.rustaceanvim) end,
  },
  {
    "AstroNvim/astrolsp",
    ---@type AstroLSPOpts
    opts = {
      handlers = { rust_analyzer = false }, -- Let rustaceanvim setup `rust_analyzer`
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = {
      ensure_installed = { "rust-analyzer" }, -- automatically install lsp
    },
  },
  {
    "cordx56/rustowl",
    version = "*", -- Latest stable version
    build = "cargo install rustowl",
    lazy = false, -- This plugin is already lazy
    opts = {},
  },
}
```

## `lua/plugins/tmux.lua`

```lua
return {
  {
    "christoomey/vim-tmux-navigator",
    event = "VeryLazy",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
    },
    keys = {
      { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
      { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
      { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
      { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
      { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
    },
  },
}
```

## `lua/plugins/frontend.lua`

```lua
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
```

## `lua/plugins/treesitter.lua`

```lua
if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- Customize Treesitter
-- --------------------
-- Treesitter customizations are handled with AstroCore
-- as nvim-treesitter simply provides a download utility for parsers

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    treesitter = {
      highlight = true, -- enable/disable treesitter based highlighting
      indent = true, -- enable/disable treesitter based indentation
      auto_install = true, -- enable/disable automatic installation of detected languages
      ensure_installed = {
        "lua",
        "vim",
        -- add more arguments for adding more treesitter parsers
      },
    },
  },
}
```

## `lua/plugins/user.lua`

```lua
-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- You can also add or configure plugins by creating files in this `plugins/` folder
-- PLEASE REMOVE THE EXAMPLES YOU HAVE NO INTEREST IN BEFORE ENABLING THIS FILE
-- Here are some examples:

---@type LazySpec
return {

  -- == Examples of Adding Plugins ==

  "andweeb/presence.nvim",
  {
    "ray-x/lsp_signature.nvim",
    event = "BufRead",
    config = function() require("lsp_signature").setup() end,
  },

  -- == Examples of Overriding Plugins ==

  -- customize dashboard options
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = table.concat({
            "           █████                              █████                     ",
            "          ░░███                              ░░███                      ",
            " ████████  ░███████    ██████   ████████   ███████   ██████  █████ █████",
            "░░███░░███ ░███░░███  ░░░░░███ ░░███░░███ ███░░███  ███░░███░░███ ░░███ ",
            " ░███ ░███ ░███ ░███   ███████  ░███ ░███░███ ░███ ░███████  ░███  ░███ ",
            " ░███ ░███ ░███ ░███  ███░░███  ░███ ░███░███ ░███ ░███░░░   ░░███ ███  ",
            " ░███████  ████ █████░░████████ ░███████ ░░████████░░██████   ░░█████   ",
            " ░███░░░  ░░░░ ░░░░░  ░░░░░░░░  ░███░░░   ░░░░░░░░  ░░░░░░     ░░░░░    ",
            -- " ░███                           ░███                                    ",
            " █████                          █████                                   ",
            " ░░░░░                          ░░░░░                                    ",
            " 𝖌𝖎𝖙𝖍𝖚𝖇:𝖕𝖍𝖆𝖕𝖉𝖊𝖛 ",
          }, "\n"),
        },
      },
    },
  },

  -- You can disable default plugins as follows:
  { "max397574/better-escape.nvim", enabled = false },

  -- You can also easily customize additional setup of plugins that is outside of the plugin's setup call
  {
    "L3MON4D3/LuaSnip",
    config = function(plugin, opts)
      -- add more custom luasnip configuration such as filetype extend or custom snippets
      local luasnip = require "luasnip"
      luasnip.filetype_extend("javascript", { "javascriptreact" })

      -- include the default astronvim config that calls the setup call
      require "astronvim.plugins.configs.luasnip"(plugin, opts)
    end,
  },

  {
    "windwp/nvim-autopairs",
    config = function(plugin, opts)
      require "astronvim.plugins.configs.nvim-autopairs"(plugin, opts) -- include the default astronvim config that calls the setup call
      -- add more custom autopairs configuration such as custom rules
      local npairs = require "nvim-autopairs"
      local Rule = require "nvim-autopairs.rule"
      local cond = require "nvim-autopairs.conds"
      npairs.add_rules(
        {
          Rule("$", "$", { "tex", "latex" })
            -- don't add a pair if the next character is %
            :with_pair(cond.not_after_regex "%%")
            -- don't add a pair if  the previous character is xxx
            :with_pair(
              cond.not_before_regex("xxx", 3)
            )
            -- don't move right when repeat character
            :with_move(cond.none())
            -- don't delete if the next character is xx
            :with_del(cond.not_after_regex "xx")
            -- disable adding a newline when you press <cr>
            :with_cr(cond.none()),
        },
        -- disable for .vim files, but it work for another filetypes
        Rule("a", "a", "-vim")
      )
    end,
  },
}
```

## `.stylua.toml`

```toml
column_width = 120
line_endings = "Unix"
indent_type = "Spaces"
indent_width = 2
quote_style = "AutoPreferDouble"
call_parentheses = "None"
collapse_simple_statement = "Always"
```

## `.luarc.json`

```json
{
  "format.enable": false
}
```

## `.neoconf.json`

```json
{
  "neodev": {
    "library": {
      "enabled": true,
      "plugins": true
    }
  },
  "neoconf": {
    "plugins": {
      "lua_ls": {
        "enabled": true
      }
    }
  },
  "lspconfig": {
    "lua_ls": {
      "Lua.format.enable": false
    }
  }
}
```

## `selene.toml`

```toml
std = "neovim"

[rules]
global_usage = "allow"
if_same_then_else = "allow"
incorrect_standard_library_use = "allow"
mixed_table = "allow"
multiple_statements = "allow"
```

## `neovim.yml`

```yaml
---
base: lua51

globals:
  vim:
    any: true
```
