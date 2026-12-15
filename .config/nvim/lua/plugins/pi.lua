-- OMP uses different command-source names than upstream Pi.
local function normalize_omp_commands(commands)
  local result = {}

  for _, command in ipairs(commands or {}) do
    local cmd = vim.deepcopy(command)

    if cmd.source == "file" or cmd.source == "custom" or cmd.source == "mcp_prompt" then
      cmd.source = "prompt"
    elseif cmd.source == "builtin" then
      cmd.source = "extension"
    end

    result[#result + 1] = cmd
  end

  return result
end

local function strip_ansi(text)
  return text:gsub("\27%[[0-9;]*m", "")
end

local function setup_pi_window_nav()
  local group = vim.api.nvim_create_augroup("UserPiWindowNav", { clear = true })

  local function map(buf, mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, {
      buffer = buf,
      silent = true,
      desc = desc,
    })
  end

  -- Prompt: idź w górę do historii, scrolluj historię bez opuszczania prompta.
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "pi-chat-prompt",
    callback = function(event)
      local pi = require("pi")

      map(event.buf, { "n", "i" }, "<C-k>", function()
        vim.cmd("stopinsert")
        pi.focus_chat_history()
      end, "Pi: focus history")

      map(event.buf, { "n", "i" }, "<C-j>", function()
        pi.focus_chat_attachments()
      end, "Pi: focus attachments")

      map(event.buf, { "n", "i" }, "<C-u>", function()
        pi.scroll_chat_history("up", 10)
      end, "Pi: scroll history up")

      map(event.buf, { "n", "i" }, "<C-d>", function()
        pi.scroll_chat_history("down", 10)
      end, "Pi: scroll history down")
    end,
  })

  -- History: idź w dół do prompta.
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "pi-chat-history",
    callback = function(event)
      local pi = require("pi")

      map(event.buf, "n", "<C-j>", function()
        pi.focus_chat_prompt()
      end, "Pi: focus prompt")

      map(event.buf, "n", "<C-k>", function()
        pi.scroll_chat_history("up", 10)
      end, "Pi: scroll history up")

      map(event.buf, "n", "<C-d>", function()
        pi.scroll_chat_history("down", 10)
      end, "Pi: scroll history down")
    end,
  })

  -- Attachments: wróć do prompta.
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "pi-chat-attachments",
    callback = function(event)
      local pi = require("pi")

      map(event.buf, "n", "<C-k>", function()
        pi.focus_chat_prompt()
      end, "Pi: focus prompt")
    end,
  })
end

return {
  {
    "alex35mil/pi.nvim",
    dependencies = { "HakonHarnes/img-clip.nvim" },
    enabled = false,

    main = "pi",
    init = function()
      setup_pi_window_nav()

      local function set_pi_highlights()
        vim.api.nvim_set_hl(0, "PiUserMessageLabel", {
          fg = "#89b4fa",
          bold = true,
        })
        vim.api.nvim_set_hl(0, "PiAgentResponseLabel", {
          fg = "#a6e3a1",
          bold = true,
        })
        -- Opcjonalnie: kolor znaczników czasu obu sekcji
        vim.api.nvim_set_hl(0, "PiMessageDateTime", {
          fg = "#6c7086",
          italic = true,
        })
      end

      set_pi_highlights()
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = set_pi_highlights,
      })
    end,

    keys = {
      { "<leader>ac", "<cmd>Pi<CR>", desc = "OMP: Open Native Chat" },
      { "<leader>ar", "<cmd>PiResume<CR>", desc = "OMP: Resume Previous Session" },
      { "<leader>as", "<cmd>PiSendMention<CR>", desc = "OMP: Add selection to chat", mode = { "n", "x" } },
      { "<leader>am", "<cmd>PiSelectModel<CR>", desc = "OMP: Select model" },
      { "<leader>at", "<cmd>PiToggleLayout<CR>", desc = "OMP: Toggle layout" },
    },

    opts = {
      -- Start OMP in RPC mode instead of Pi.
      process = {
        cmd = { "omp", "--mode", "rpc" },
      },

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

      -- Compatibility layer between OMP RPC and Pi RPC.
      rpc = {
        map_command = function(cmd)
          if cmd.type == "get_commands" then
            local mapped = vim.deepcopy(cmd)
            mapped.type = "get_available_commands"
            return mapped
          end

          return cmd
        end,

        map_event = function(msg, ctx)
          -- Forward OMP command output as a Neovim notification.
          if msg.type == "command_output" then
            local text = strip_ansi(msg.text or "")

            if text ~= "" then
              vim.schedule(function()
                require("pi.notify").info(text)
              end)
            end

            return nil
          end

          -- OMP's ready event is not needed by pi.nvim.
          if msg.type == "ready" then
            return nil
          end

          -- Translate OMP command-list response.
          if msg.type == "response" and msg.command == "get_available_commands" then
            local mapped = vim.deepcopy(msg)
            mapped.command = "get_commands"

            if mapped.data then
              mapped.data.commands = normalize_omp_commands(mapped.data.commands)
            end

            return mapped
          end

          -- Keep slash-command completion synchronized.
          if msg.type == "available_commands_update" then
            ctx.set_commands(normalize_omp_commands(msg.commands))
            return nil
          end

          return msg
        end,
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
