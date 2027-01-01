local profile = vim.env.ACLAP_DOTFILES_PROFILE or "home"
local profiles = {
  home = true,
  work = true,
}

if not profiles[profile] then
  error("Unknown ACLAP_DOTFILES_PROFILE profile: " .. profile)
end

local specs = {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    keys = {
      {
        "<leader>ac",
        "<cmd>CodeCompanionChat Toggle<cr>",
        desc = "AI Chat",
      },
      {
        "<leader>aa",
        "<cmd>CodeCompanionActions<cr>",
        desc = "AI Actions",
      },
      {
        "<leader>as",
        "<cmd>CodeCompanionChat Add<cr>",
        mode = "v",
        desc = "Add selection to AI chat",
      },
    },
    config = function(_, opts)
      require("codecompanion").setup(opts)

      -- CodeCompanion strips the ACP model description, so pickers only show
      -- the friendly name. Restore the full model ID (e.g. deepseek/deepseek-v4-flash).
      local acp = require("codecompanion.acp")
      if not acp._full_model_ids then
        local get_models = acp.get_models
        acp.get_models = function(self)
          local models = get_models(self)
          for _, model in ipairs(models and models.availableModels or {}) do
            model.description = model.modelId
          end
          return models
        end
        acp._full_model_ids = true
      end
    end,
    opts = {
      opts = {
        per_project_config = {
          files = {
            ".codecompanion.lua",
          },
        },
      },
      adapters = {
        acp = {
          omp = function()
            return require("codecompanion.adapters").extend({
              name = "omp",
              formatted_name = "omp",
              type = "acp",
              roles = {
                llm = "assistant",
                user = "user",
              },
              opts = {
                vision = true,
              },
              commands = {
                default = {
                  "omp",
                  "acp",
                },
              },
              defaults = {
                auth_method = "agent",
                mcpServers = {},
                timeout = 20000,
              },
              parameters = {
                protocolVersion = 1,
                clientCapabilities = {
                  fs = {
                    readTextFile = true,
                    writeTextFile = true,
                  },
                },
                clientInfo = {
                  name = "CodeCompanion.nvim",
                  version = "1.0.0",
                },
              },
              handlers = {
                lifecycle = {
                  setup = function()
                    return true
                  end,
                },
                request = {
                  build_messages = require("codecompanion.adapters.acp.helpers").build_messages,
                },
              },
            })
          end,
        },
      },

      display = {
        chat = {
          title = {
            -- The winbar keeps the adapter, model and reasoning level in view
            position = "winbar",
            text = {
              winbar = function(metadata)
                local function escape(text)
                  return (text:gsub("%%", "%%%%"))
                end

                local title = escape(metadata.title or "CodeCompanion.nvim")
                local options = metadata.config_options or {}
                local model = options.model
                local model_name = model and (model.name or model.current) or metadata.adapter.model

                local label = metadata.adapter.name
                if model_name and model_name ~= "default" then
                  label = label .. " · " .. model_name
                end

                local thinking = options.thought_level
                if thinking and thinking.current and thinking.current ~= "off" then
                  label = label .. " · " .. thinking.current
                end

                return string.format("%%#CodeCompanionChatHeader# %s%%*%%=%%#Comment#%s ", title, escape(label))
              end,
            },
          },
        },
      },
    },
  },
}

return vim.list_extend(specs, require("codecompanion." .. profile))
