return {
  {
    "LazyVim/LazyVim",
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },

  {
    "folke/snacks.nvim",
    priority = 1000,
    opts = {
      picker = {
        enabled = true,
        sources = {
          smart = {
            multi = {
              {
                finder = function(opts, ctx)
                  if not Snacks.git.get_root() then return {} end
                  return require("snacks.picker.source.git").status(opts, ctx)
                end,
              },
              {
                finder = function()
                  local items = {}
                  local total = vim.fn.histnr(":")
                  for i = total, math.max(1, total - 200), -1 do
                    local cmd = vim.fn.histget(":", i)
                    local arg = cmd:match("^%s*e[dit]*!?%s+([^%s]+)")
                    if arg and not arg:match("^[%+%*%%#]") then
                      local path = vim.fn.fnamemodify(vim.fn.expand(arg), ":p")
                      if vim.uv.fs_stat(path) then items[#items + 1] = { file = path, text = path } end
                    end
                  end
                  return items
                end,
              },
              "recent",
              "files",
            },
            transform = function(item, ctx)
              if require("snacks.picker.transform").unique_file(item, ctx) == false then return false end
              local bonuses = { [1] = 60, [2] = 40, [3] = 20 }
              item.score_add = (item.score_add or 0) + (bonuses[item.source_id] or 0)
            end,
          },
        },
        actions = {
          confirm_preview = function(picker, item)
            local target = item or picker:current()
            if not target then return end
            if target.buf or Snacks.picker.util.path(target) then
              if picker.preview and picker.preview.win and picker.preview.win:win_valid() then
                target.pos = vim.api.nvim_win_get_cursor(picker.preview.win.win)
              end
              Snacks.picker.actions.jump(picker, target, { cmd = "edit" })
            else
              picker:action("confirm")
            end
          end,
        },
        win = {
          input = {
            keys = {
              ["<C-Tab>"] = { "cycle_win", mode = { "n", "i" } },
            },
          },
          list = {
            keys = {
              ["<C-Tab>"] = "cycle_win",
            },
          },
          preview = {
            keys = {
              ["<C-Tab>"] = "cycle_win",
              ["<CR>"] = "confirm_preview",
            },
          },
        },
      },
      notifier = { enabled = true, timeout = 2000 },
      statuscolumn = { enabled = true },
      scroll = { enabled = false },
    },
  },

  {
    "folke/persistence.nvim",
    event = "BufReadPre",
  },

  { "akinsho/bufferline.nvim", enabled = false },
  { "Yu-Leo/blame-column.nvim" },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" },
    opts = {
      html = { comment = { conceal = false } },
      latex = { enabled = false },
    },
  },

  {
    "nvim-mini/mini.hipatterns",
    opts = {
      highlighters = {
        tab_after_nontab = { group = "ExtraWhitespace", pattern = "[^\t]()\t+()" },
        trailing_whspace = { group = "ExtraWhitespace", pattern = "%f[%s]%s*$" },
        spaces_befor_tab = { group = "ExtraWhitespace", pattern = " +\t%s*" },
        tab_before_space = { group = "ExtraWhitespace", pattern = "\t+ %s*" },
        line_over_length = { group = "OverLength", pattern = "^" .. (("."):rep(160)) .. "().+" },

        fixm = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
        hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
        todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
        note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
      },
    },
  },

  {
    "nickjvandyke/opencode.nvim",
    version = "*", -- Latest stable release
    dependencies = {
      {
        "folke/snacks.nvim",
        optional = true,
        opts = {
          input = {}, -- Enhances `ask()`
          picker = { -- Enhances `select()`
            actions = { opencode_send = function(...) return require("opencode").snacks_picker_send(...) end },
            win = { input = { keys = { ["<A-a>"] = { "opencode_send", mode = { "n", "i" } } } } },
          },
        },
      },
    },
    config = function() vim.o.autoread = true end,
  },

  {
    "saghen/blink.cmp",
    version = "1.*", -- use a release tag to download pre-built binaries
    opts = {
      keymap = { preset = "enter" },
      completion = { list = { selection = { preselect = false, auto_insert = false } } },
      sources = {
        default = { "buffer" },
        providers = {
          lsp = { fallbacks = {} },
          buffer = {
            opts = {
              -- completion from all open buffers
              get_bufnrs = function()
                return vim.tbl_filter(function(bufnr) return vim.bo[bufnr].buftype == "" end, vim.api.nvim_list_bufs())
              end,
            },
          },
        },
      },
    },
  },

  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        trim_whitespace = {
          options = { trims_blank_line = false },
        },
      },
      formatters_by_ft = {
        perl = { "perltidy" },
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.perl = { "perlcritic" }
    end,
  },

  {
    "Exafunction/codeium.nvim",
    dependencies = {
      "saghen/blink.cmp",
    },
    config = function()
      require("codeium").setup({
        enable_cmp_source = true,
        virtual_text = {
          enabled = true,
          manual = true,
          idle_delay = 50,
          map_keys = true,
          key_bindings = {
            accept = "<Tab>",
            accept_word = "<C-w>",
            accept_line = "<C-l>",
            next = "<C-f>",
            prev = "<C-u>",
            clear = "<C-x>",
          },
        },
      })

      vim.api.nvim_set_hl(0, "CodeiumSuggestion", { link = "Comment" })
    end,
  },

  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
      { "tpope/vim-dadbod", lazy = true },
      { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
    },
    cmd = {
      "DBUI",
      "DBUIToggle",
      "DBUIAddConnection",
      "DBUIFindBuffer",
    },
  },

  -- most preferred colorschemes
  { "catppuccin/nvim" },
  { "folke/tokyonight.nvim" },
  { "tiagovla/tokyodark.nvim" },
  { "rebelot/kanagawa.nvim" },
  { "Mofiqul/dracula.nvim" },
  { "nickkadutskyi/jb.nvim" },
  { "loctvl842/monokai-pro.nvim", config = function() require("monokai-pro").setup() end },

  -- additional colorschemes
  { "EdenEast/nightfox.nvim" },
  { "rose-pine/neovim", name = "rose-pine", config = function() require("rose-pine").setup({}) end },
  { "marko-cerovac/material.nvim" },
  { "shaunsingh/nord.nvim" },
  { "navarasu/onedark.nvim" },
  { "projekt0n/github-nvim-theme" },
  { "bluz71/vim-moonfly-colors" },
  { "bluz71/vim-nightfly-colors" },
  { "ribru17/bamboo.nvim", config = function() require("bamboo").setup({}) end },
  { "the-coding-doggo/batman.nvim" },
  { "ellisonleao/gruvbox.nvim" },
  { "sainnhe/gruvbox-material" },
  { "sainnhe/everforest" },
  { "sainnhe/sonokai" },
  { "eldritch-theme/eldritch.nvim" },
  { "ankushbhagats/pastel.nvim" },
  { "lfenzo/fusion.nvim" },
  { "nyoom-engineering/oxocarbon.nvim" },
  { "vague-theme/vague.nvim" },
  { "zenbones-theme/zenbones.nvim" },
  { "AlexvZyl/nordic.nvim" },
  { "savq/melange-nvim" },
  { "rmehri01/onenord.nvim" },
  { "ntk148v/habamax.nvim" },
  { "uloco/bluloco.nvim" },
  { "dgox16/oldworld.nvim", lazy = false },
  { "daschw/leaf.nvim", config = function() require("leaf").setup({ theme = "dark", contrast = "medium" }) end },
  { "brargenzilian/darcula-solid.nvim", dependencies = { "rktjmp/lush.nvim" } },
  { "adisen99/apprentice.nvim", dependencies = { "rktjmp/lush.nvim" } },
  { "rockyzhang24/arctic.nvim", dependencies = { "rktjmp/lush.nvim" } },
  { "adisen99/codeschool.nvim", dependencies = { "rktjmp/lush.nvim" } },
  { "PyGamer0/darc.nvim", dependencies = { "rktjmp/lush.nvim" } },
  { "muchzill4/doubletrouble", dependencies = { "rktjmp/lush.nvim" } },
  { "npxbr/gruvbox.nvim", dependencies = { "rktjmp/lush.nvim" } },
  { "metalelf0/jellybeans-nvim", dependencies = { "rktjmp/lush.nvim" } },
  { "meliora-theme/neovim", dependencies = { "rktjmp/lush.nvim" } },

  --
  -- plugins to consider in the future
  --
  -- interesing addon
  -- {
  --   "chrisgrieser/nvim-various-textobjs",
  --   event = "VeryLazy",
  --   opts = {
  --     keymaps = {
  --       useDefaults = true,
  --     },
  --   },
  -- },
  --
  -- to track keybinds usage like in IDEA
  -- opencode -s ses_02458b70bffeUkkE7AoErYFGpS
  -- https://github.com/yutkat/my-neovim-pluginlist
  -- https://github.com/yutkat/my-neovim-pluginlist/blob/main/analytics.md
  -- https://github.com/gmatheu/keymap-stats.nvim
  -- https://www.reddit.com/r/neovim/comments/18sybv3/hawtkeysnvim_suggest_new_easy_to_hit_keymaps_and/
  -- https://github.com/tris203/hawtkeys.nvim#usage
  --
  --
}

-- vim: ts=2 sts=2 sw=2 et
