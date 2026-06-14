-- ~/.config/nvim/init.lua
-- Modern Neovim — Catppuccin Mocha, lazy.nvim, treesitter, LSP, telescope.
-- Lightweight hand-rolled config (no heavy distro).

-- ===== Leader (must be set before plugins) =================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ===== Core options =======================================================
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"      -- share system clipboard
opt.termguicolors = true           -- 24-bit color (matches your truecolor term)
opt.signcolumn = "yes"
opt.cursorline = true
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.expandtab = true               -- spaces, not tabs
opt.tabstop = 4
opt.shiftwidth = 4
opt.smartindent = true
opt.ignorecase = true
opt.smartcase = true               -- case-sensitive only if you type a capital
opt.splitright = true
opt.splitbelow = true
opt.undofile = true                -- persistent undo across sessions
opt.swapfile = false
opt.updatetime = 250
opt.timeoutlen = 400
opt.completeopt = "menu,menuone,noselect"
opt.fillchars = { eob = " " }      -- hide ~ on empty lines

-- ===== Bootstrap lazy.nvim ================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ===== Plugins ============================================================
require("lazy").setup({
  -- Theme ------------------------------------------------------------------
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = false,
        integrations = {
          treesitter = true,
          telescope = true,
          gitsigns = true,
          nvimtree = true,
          which_key = true,
          cmp = true,
          mason = true,
          native_lsp = { enabled = true },
          indent_blankline = { enabled = true },
          dap = { enabled = true, enable_ui = true },
        },
      })
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  { "nvim-tree/nvim-web-devicons", lazy = true },

  -- Syntax highlighting ----------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = {
          "lua", "vim", "vimdoc", "bash", "python", "javascript",
          "typescript", "json", "yaml", "toml", "markdown",
          "markdown_inline", "html", "css", "c",
          "go", "gomod", "gosum", "gowork",
        },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- Statusline -------------------------------------------------------------
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons", "catppuccin" },
    config = function()
      require("lualine").setup({
        options = {
          theme = "catppuccin-mocha",
          globalstatus = true,
          section_separators = "",
          component_separators = "|",
        },
      })
    end,
  },

  -- File explorer ----------------------------------------------------------
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        view = { width = 32 },
        renderer = { group_empty = true },
        filters = { dotfiles = false },
      })
    end,
  },

  -- Fuzzy finder -----------------------------------------------------------
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("telescope").setup({
        defaults = { path_display = { "truncate" } },
        pickers = {
          find_files = {
            -- Ubuntu ships fd as 'fdfind'
            find_command = { "fdfind", "--type", "f", "--strip-cwd-prefix", "--hidden", "--exclude", ".git" },
          },
        },
      })
    end,
  },

  -- Git, editing QoL -------------------------------------------------------
  { "lewis6991/gitsigns.nvim", config = true },
  { "windwp/nvim-autopairs", event = "InsertEnter", config = true },
  { "numToStr/Comment.nvim", config = true },
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", config = true },
  { "folke/which-key.nvim", event = "VeryLazy", config = true },

  -- Completion + snippets --------------------------------------------------
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      require("luasnip.loaders.from_vscode").lazy_load()
      cmp.setup({
        snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
        window = {
          completion = cmp.config.window.bordered(),
          documentation = cmp.config.window.bordered(),
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
            else fallback() end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then luasnip.jump(-1)
            else fallback() end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  -- LSP --------------------------------------------------------------------
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "williamboman/mason.nvim", config = true },
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      require("mason").setup()
      local caps = require("cmp_nvim_lsp").default_capabilities()
      -- Apply completion capabilities to every server (Neovim 0.11 API)
      vim.lsp.config("*", { capabilities = caps })
      -- mason-lspconfig auto-enables installed servers; lua_ls for editing config
      pcall(function()
        require("mason-lspconfig").setup({ ensure_installed = { "lua_ls", "gopls" } })
      end)
    end,
  },

  -- Debugging (DAP) --------------------------------------------------------
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "leoluz/nvim-dap-go",
      "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      dapui.setup()
      require("dap-go").setup()                -- auto-configures Delve for Go
      require("nvim-dap-virtual-text").setup() -- show variable values inline

      -- Open/close the debug UI automatically with the session
      dap.listeners.before.attach.dapui_config = function() dapui.open() end
      dap.listeners.before.launch.dapui_config = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
      dap.listeners.before.event_exited.dapui_config = function() dapui.close() end

      -- Breakpoint / stop-line signs (Catppuccin diagnostic colors)
      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "Visual" })

      local m = vim.keymap.set
      m("n", "<F5>",  dap.continue,          { desc = "Debug: start/continue" })
      m("n", "<F10>", dap.step_over,         { desc = "Debug: step over" })
      m("n", "<F11>", dap.step_into,         { desc = "Debug: step into" })
      m("n", "<F12>", dap.step_out,          { desc = "Debug: step out" })
      m("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: toggle breakpoint" })
      m("n", "<leader>dB", function() dap.set_breakpoint(vim.fn.input("Condition: ")) end, { desc = "Debug: conditional breakpoint" })
      m("n", "<leader>dr", dap.repl.open,    { desc = "Debug: open REPL" })
      m("n", "<leader>du", dapui.toggle,     { desc = "Debug: toggle UI" })
      m("n", "<leader>dt", function() require("dap-go").debug_test() end, { desc = "Debug: nearest Go test" })
    end,
  },
}, {
  ui = { border = "rounded" },
  change_detection = { notify = false },
})

-- ===== Diagnostics look ===================================================
vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  severity_sort = true,
  float = { border = "rounded" },
})

-- ===== Keymaps ============================================================
local map = vim.keymap.set

-- General
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- File explorer
map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Explorer toggle" })

-- Telescope
map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", { desc = "Live grep" })
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", { desc = "Help tags" })
map("n", "<leader>fr", "<cmd>Telescope oldfiles<cr>", { desc = "Recent files" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Move selected lines (visual)
map("v", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- LSP keymaps wire up only when a server attaches
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local o = { buffer = ev.buf }
    map("n", "gd", vim.lsp.buf.definition, o)
    map("n", "gr", vim.lsp.buf.references, o)
    map("n", "K", vim.lsp.buf.hover, o)
    map("n", "<leader>rn", vim.lsp.buf.rename, o)
    map("n", "<leader>ca", vim.lsp.buf.code_action, o)
    map("n", "<leader>fd", vim.lsp.buf.format, o)
    map("n", "[d", vim.diagnostic.goto_prev, o)
    map("n", "]d", vim.diagnostic.goto_next, o)
  end,
})
