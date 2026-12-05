return {
  {
    "alex35mil/pi.nvim",
    dependencies = { "HakonHarnes/img-clip.nvim" },

    main = "pi",
    init = function()
      -- local function set_pi_highlights()
      --   vim.api.nvim_set_hl(0, "PiUserMessageLabel", {
      --     fg = "#89b4fa",
      --     bold = true,
      --   })
      --   vim.api.nvim_set_hl(0, "PiAgentResponseLabel", {
      --     fg = "#a6e3a1",
      --     bold = true,
      --   })
      --   -- Opcjonalnie: kolor znaczników czasu obu sekcji
      --   vim.api.nvim_set_hl(0, "PiMessageDateTime", {
      --     fg = "#6c7086",
      --     italic = true,
      --   })
      -- end
      --
      -- set_pi_highlights()
      -- vim.api.nvim_create_autocmd("ColorScheme", {
      --   callback = set_pi_highlights,
      -- })
    end,

    keys = {
      { "<leader>ac", "<cmd>Pi<CR>", desc = "PI: Open Native Chat" },
      { "<leader>ar", "<cmd>PiResume<CR>", desc = "PI: Resume Previous Session" },
      { "<leader>as", "<cmd>PiSendMention<CR>", desc = "PI: Add selection to chat", mode = { "n", "x" } },
      { "<leader>am", "<cmd>PiSelectModel<CR>", desc = "PI: Select model" },
      { "<leader>at", "<cmd>PiToggleLayout<CR>", desc = "PI: Toggle layout" },
    },

    opts = {
      layout = {
        side = {
          width = 110,
        },
        float = {
          width = 0.8,
          height = 0.9,
        },
      },

      statusline = {

        layout = {
          left = { "context", " ", "queue", " ", "cost" },
          right = { "thinking", " ", "model" },
        },
        components = {
          context = { icon = "", warn = 50, error = 90 },
          attention = { icon = "󰵚", counter = false },
          queue = { icon = false },
          model = { icon = "󰚩" },
          thinking = { icon = "󰟶" },
        },
      },
    },
  },
  {
    "saghen/blink.cmp",
    optional = true,
    opts = function(_, opts)
      opts.sources = opts.sources or {}
      opts.sources.providers = opts.sources.providers or {}
      opts.sources.per_filetype = opts.sources.per_filetype or {}

      -- pi.nvim completion provider
      opts.sources.providers.pi = {
        name = "Pi",
        module = "pi.completion.blink",
      }

      -- Enable Pi completion only in Pi prompt
      opts.sources.per_filetype["pi-chat-prompt"] = {
        "pi",
      }
    end,
  },
}
