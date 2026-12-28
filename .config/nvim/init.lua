vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.markdown_fenced_languages = { "ts=typescript" }

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.showmode = false
opt.breakindent = true
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.splitright = true
opt.splitbelow = true
opt.list = true
opt.listchars = { tab = "→ ", trail = "·", nbsp = "␣" }
opt.inccommand = "split"
opt.scrolloff = 10
opt.gdefault = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.wrap = false

local map = vim.keymap.set
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic location list" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader><leader>", "<C-^>")
map({ "n", "v" }, "<leader>y", '"*y')
map("n", "<leader>cfp", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
end, { desc = "Copy current file path" })

-- Restore the last cursor position if the line still exists.
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(0) then
      vim.api.nvim_win_set_cursor(0, mark)
    end
  end,
})

local function setup_telescope()
  local telescope = require("telescope")
  local dropdown = require("telescope.themes").get_dropdown
  telescope.setup({
    extensions = { ["ui-select"] = dropdown() },
  })
  pcall(telescope.load_extension, "fzf")
  telescope.load_extension("ui-select")

  local builtin = require("telescope.builtin")
  -- $HOME is the dotfiles repo, not a project root.
  map("n", "<C-p>", function()
    local root = vim.fs.root(vim.fn.getcwd(), ".git")
    if not root or root == vim.env.HOME or not pcall(builtin.git_files) then
      builtin.find_files()
    end
  end)

  map("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
  map("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })
  map("n", "<leader>sf", builtin.find_files, { desc = "[S]earch [F]iles" })
  map("n", "<leader>ss", builtin.builtin, { desc = "[S]earch [S]elect Telescope" })
  map("n", "<leader>sw", builtin.grep_string, { desc = "[S]earch current [W]ord" })
  map("n", "<leader>sg", builtin.live_grep, { desc = "[S]earch by [G]rep" })
  map("n", "<leader>sd", builtin.diagnostics, { desc = "[S]earch [D]iagnostics" })
  map("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
  map("n", "<leader>s.", builtin.oldfiles, { desc = "[S]earch Recent Files (\".\" for repeat)" })

  map("n", "<leader>/", function()
    builtin.current_buffer_fuzzy_find(dropdown {
      winblend = 10,
      previewer = false,
    })
  end, { desc = "[/] Fuzzily search in current buffer" })

  map("n", "<leader>s/", function()
    builtin.live_grep {
      grep_open_files = true,
      prompt_title = "Live Grep in Open Files",
    }
  end, { desc = "[S]earch [/] in Open Files" })

  map("n", "<leader>sn", function()
    builtin.find_files { cwd = vim.fn.stdpath "config" }
  end, { desc = "[S]earch [N]eovim files" })

  map("n", "<leader>ed", function()
    builtin.git_files { cwd = vim.env.HOME }
  end, { desc = "[E]dit [D]otfiles" })
end

local function setup_lsp()
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
    callback = function(event)
      local builtin = require("telescope.builtin")
      local function bind(keys, func, desc)
        map("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
      end
      bind("gd", builtin.lsp_definitions, "[G]oto [D]efinition")
      bind("gr", builtin.lsp_references, "[G]oto [R]eferences")
      bind("gI", builtin.lsp_implementations, "[G]oto [I]mplementation")
      bind("<leader>ds", builtin.lsp_document_symbols, "[D]ocument [S]ymbols")
      bind("<leader>ws", builtin.lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")
      bind("<leader>D", builtin.lsp_type_definitions, "Type [D]efinition")
      bind("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
      bind("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
      bind("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
      bind("<leader>f", vim.lsp.buf.format, "[F]ormat")
      bind("<leader>ee", vim.diagnostic.open_float, "Hover [E]rrors")
      bind("K", function()
        vim.lsp.buf.hover({ border = "rounded", max_height = 25, max_width = 120 })
      end, "Document hover")

      bind("<leader>th", function()
        local hints = vim.lsp.inlay_hint
        local filter = { bufnr = event.buf }
        hints.enable(not hints.is_enabled(filter), filter)
      end, "[T]oggle Inlay [H]ints")
    end
  })

  vim.diagnostic.config({
    severity_sort = true,
    float = { border = "rounded", source = "if_many" },
    underline = { severity = vim.diagnostic.severity.ERROR },
    virtual_text = { source = "if_many", spacing = 2 },
  })

  vim.lsp.config("rust_analyzer", {
    settings = {
      ["rust-analyzer"] = {
        checkOnSave = true,
        files = { excludeDirs = { ".venv", "node_modules" } },
      }
    }
  })
  vim.lsp.config("basedpyright", {
    settings = {
      basedpyright = {
        typeCheckingMode = "standard",
      },
      python = {
        venvPath = ".venv",
        pythonPath = ".venv/bin/python",
      }
    },
  })
  vim.lsp.config("oxlint", {
    settings = {
      typeAware = true,
    },
  })
  vim.lsp.config("tombi", {
    cmd = { "uvx", "tombi", "lsp" },
  })
  vim.lsp.enable("tombi")
  require("mason-lspconfig").setup()
end

-- Telescope can open deno: URIs without going through denols' definition handler.
vim.api.nvim_create_autocmd("BufReadCmd", {
  pattern = "deno:/*",
  callback = function(event)
    local client = vim.lsp.get_clients({ name = "denols" })[1]
    if not client then
      return
    end
    local response = client:request_sync("deno/virtualTextDocument", {
      textDocument = { uri = event.match },
    }, 2000, event.buf)
    if not response or type(response.result) ~= "string" then
      return
    end

    vim.api.nvim_buf_set_lines(event.buf, 0, -1, false, vim.split(response.result, "\n"))
    local bo = vim.bo[event.buf]
    bo.readonly = true
    bo.modified = false
    bo.modifiable = false
    vim.lsp.buf_attach_client(event.buf, client.id)
    bo.filetype = event.match:match("%.md$") and "markdown" or "typescript"
  end,
})

local function setup_treesitter()
  require("nvim-treesitter").install {
    'typescript', 'python', 'bash', 'c', 'diff', 'html', 'lua', 'luadoc',
    'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc',
  }
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
    callback = function(event)
      -- Not every filetype has a parser.
      if pcall(vim.treesitter.start, event.buf) then
        vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end,
  })
end

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath })
  assert(vim.v.shell_error == 0, "Failed to clone lazy.nvim:\n" .. out)
end
opt.rtp:prepend(lazypath)

require("lazy").setup({
  "tpope/vim-surround",
  "tpope/vim-sleuth",
  "nvim-tree/nvim-web-devicons",
  {
    "nvim-telescope/telescope.nvim",
    event = "VimEnter",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-ui-select.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function()
          return vim.fn.executable("make") == 1
        end,
      },
    },
    config = setup_telescope,
  },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = { library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } } },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "williamboman/mason.nvim", opts = {} },
      "williamboman/mason-lspconfig.nvim",
      { "j-hui/fidget.nvim", opts = {} },
    },
    config = setup_lsp,
  },
  {
    "saghen/blink.cmp",
    dependencies = "rafamadriz/friendly-snippets",
    version = "*",
    -- Keep buffer completions visible alongside LSP results.
    opts = { sources = { providers = { lsp = { fallbacks = {} } } } },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    dependencies = {
      { "nvim-treesitter/nvim-treesitter-context", opts = { max_lines = 1 } },
    },
    config = setup_treesitter,
  },
  {
    "folke/todo-comments.nvim",
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false }
  },
  {
    "catppuccin/nvim",
    config = function()
      vim.cmd.colorscheme "catppuccin"
    end
  },
  {
    "almo7aya/openingh.nvim",
    keys = {
      { "<leader>gh", ":OpenInGHFile <CR>",      mode = "n" },
      { "<leader>gh", ":OpenInGHFileLines <CR>", mode = "v" }
    }
  },
  {
    "saecki/crates.nvim",
    tag = "stable",
    opts = {},
  },
  {
    "rbong/vim-flog",
    cmd = { "Flog", "Flogsplit", "Floggit" },
    dependencies = { "tpope/vim-fugitive" },
    keys = { { "<leader>l", ":Flog<CR>" } }
  },
  {
    "stevearc/oil.nvim",
    event = { "VimEnter */*,.*", "BufNew */*,.*" },
    opts = {},
    keys = { { "-", ":Oil<CR>" } }
  },
  {
    "manzt/gfm.nvim",
    build = "cargo build --release",
  },
  "github/copilot.vim",
}, {
  dev = { path = "~/github/manzt" },
})
