local config = require('ollama-completion.config')
local completion = require('ollama-completion.completion')
local llm = require('ollama-completion.llm')

---@class OllamaCompletionPlugin
local M = {}

--- Initialize the plugin
---@param opts OllamaCompletionOptions|nil User configuration
function M.setup(opts)
  -- 1. Setup config
  config.setup(opts)
  -- 2. Setup autocommands to trigger completion on movement,
  --    unless the plugin starts disabled
  if config.options.enable_at_startup then
    completion.setup_autocmds()
  end

  -- 3. Define highlight group for completion virtual text
  vim.api.nvim_set_hl(0, 'OllamaCompletion', { fg = config.options.highlight_color })

  -- 4. Set keymaps to accept completion in insert mode.
  --    When no suggestion is pending, the original key is fed through
  --    (e.g., <Tab> still inserts a tab).
  local function accept_handler(accept_fn, key)
    return function()
      -- Try to accept the current completion
      if not accept_fn() then
        -- No completion to accept: feed the original key
        local original = vim.api.nvim_replace_termcodes(key, true, true, true)
        vim.api.nvim_feedkeys(original, 'n', true)
      end
    end
  end

  ---@type string
  local accept_key = config.options.accept_key
  vim.keymap.set('i', accept_key, accept_handler(completion.accept, accept_key), {
    silent = true,
    desc = 'Accept Ollama completion',
  })

  ---@type string
  local accept_line_key = config.options.accept_line_key
  vim.keymap.set('i', accept_line_key, accept_handler(completion.accept_line, accept_line_key), {
    silent = true,
    desc = 'Accept first line of Ollama completion',
  })

  vim.api.nvim_create_user_command('OllamaCompletionEnable', function()
    completion.enable()
  end, {
    desc = 'Enable Ollama completion',
  })

  vim.api.nvim_create_user_command('OllamaCompletionDisable', function()
    completion.disable()
  end, {
    desc = 'Disable Ollama completion',
  })

  vim.api.nvim_create_user_command('OllamaCompletionToggle', function()
    completion.toggle()
  end, {
    desc = 'Toggle Ollama completion',
  })

  vim.api.nvim_create_user_command('OllamaCompletionReconnect', function()
    llm.resume()
    completion.trigger(true)
  end, {
    desc = 'Resume Ollama completion requests and trigger a new connection attempt',
  })
end

return M
