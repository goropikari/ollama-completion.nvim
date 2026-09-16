# ollama-completion.nvim

A lightweight, local-first inline code completion plugin for Neovim. It provides real-time, context-aware suggestions using local LLMs (like Qwen2.5-Coder) via [Ollama](https://ollama.ai/).

## Features

- **Local & Private**: Powered by Ollama—no external APIs, keys, or data leaving your machine.
- **Context-Aware**: Utilizes code both before and after the cursor for smarter, Fill-In-the-Middle (FIM) completions.
- **Async & Fast**: Non-blocking requests using `vim.system` for a smooth typing experience.
- **Debounced Triggering**: Configurable delays to avoid excessive LLM calls while typing.
- **Spinner Animation**: Visual feedback with an animated spinner while waiting for completions.
- **Manual Recovery**: Stops automatic retries after a connection failure until you explicitly reconnect.
- **Fully Typed**: LuaLS (Lua Language Server) annotations for full configuration autocompletion and type safety.

## Requirements

- Neovim 0.11+
- [Ollama](https://ollama.ai/)
- A code-generation model (e.g., `qwen2.5-coder:3b`)
  - _Recommendation_: Use models optimized for Fill-In-the-Middle (FIM).

## Installation

### [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  'goropikari/ollama-completion.nvim',
  event = 'InsertEnter', -- Load only when entering Insert mode
  opts = {
    model = 'qwen2.5-coder:3b',
  },
}
```

## Configuration

The plugin uses sensible defaults, but you can override any setting via `opts`. The `setup()` function is automatically called by lazy.nvim.

````lua
{
  'goropikari/ollama-completion.nvim',
  opts = {
    model = 'qwen2.5-coder:3b',     -- Ollama model name
    url = 'http://localhost:11434', -- Ollama API endpoint
    enable_at_startup = true,       -- Start with completion enabled
    accept_key = '<Tab>',           -- Key to accept the current suggestion
    accept_line_key = '<S-Tab>',    -- Key to accept only the first line of the suggestion
    debounce_ms = 500,              -- Wait time before calling LLM (ms)
    context_lines_before = 50,      -- Number of lines before cursor for context
    context_lines_after = 50,       -- Number of lines after cursor for context
    highlight_color = '#808080',    -- HEX color for virtual text (e.g., '#808080')
    show_spinner = true,            -- Show animated spinner while waiting for completion

    -- Advanced Ollama/LLM options
    options = {
      temperature = 0.0,            -- Control randomness (0.0 = deterministic)
      top_p = 0.9,                  -- Nucleus sampling threshold
      stop = {                      -- Stop tokens to prevent excessive generation
        '<|fim_prefix|>',
        '<|fim_suffix|>',
        '<|fim_middle|>',
        '<|file_sep|>',
        '<|endoftext|>',
        '```',
      },
      num_predict = 64,             -- Max tokens to predict per request
    },

    -- Prompt template: Can be a string with %s placeholders or a function(prefix, suffix)
    prompt_template = function(prefix, suffix)
      return string.format('<|fim_prefix|>%s<|fim_suffix|>%s<|fim_middle|>', prefix, suffix)
    end,
  },
}
````

## Usage

1. **Trigger**: Suggestions appear automatically as you type in **Insert Mode** after the debounce period.
2. **Visual**: The suggestion is displayed as "virtual text" (ghost text) after the cursor.
3. **Accept**: Press your configured `accept_key` (default: `<Tab>`) to insert the suggestion into your buffer.
4. **Accept first line**: Press your configured `accept_line_key` (default: `<S-Tab>`) to insert only the first suggested line; the rest stays visible as ghost text, and pressing the key again accepts the next one. `<Tab>` still accepts everything at once.
5. **Reject**: Continue typing or leave Insert Mode to clear the current suggestion.
6. **Reconnect**: If Ollama is unreachable, automatic requests pause after the first failed attempt. Run `:OllamaCompletionReconnect` to allow another connection attempt.

## Commands

| Command | Description |
| --- | --- |
| `:OllamaCompletionEnable` | Enable completion (registers the triggering autocommands). |
| `:OllamaCompletionDisable` | Disable completion and clear any pending suggestion. |
| `:OllamaCompletionToggle` | Toggle completion on/off. |
| `:OllamaCompletionReconnect` | Resume requests after a connection failure and immediately try one new completion request. |

## Lua API

### Public API

| Expression | Signature | Description |
| --- | --- | --- |
| `require('ollama-completion').setup` | `setup(opts?: OllamaCompletionOptions)` | Configure the plugin, register autocommands, define highlights, keymaps, and user commands. |

### Options Type

| Field | Type | Description |
| --- | --- | --- |
| `model` | `string` | Ollama model name. |
| `url` | `string` | Ollama API endpoint. |
| `enable_at_startup` | `boolean` | Start with completion enabled (default `true`). |
| `accept_key` | `string` | Key used to accept the current suggestion. |
| `accept_line_key` | `string` | Key used to accept only the first line of the suggestion. |
| `debounce_ms` | `number` | Delay before sending a completion request. |
| `context_lines_before` | `number` | Number of context lines collected before the cursor. |
| `context_lines_after` | `number` | Number of context lines collected after the cursor. |
| `highlight_color` | `string` | Highlight color for ghost text. |
| `show_spinner` | `boolean` | Show spinner while waiting for a response. |
| `options` | `OllamaLLMOptions` | Request options passed to Ollama. |
| `prompt_template` | `string \| fun(prefix: string, suffix: string): string` | Prompt template or prompt builder function. |

### `OllamaLLMOptions`

| Field | Type | Description |
| --- | --- | --- |
| `temperature` | `number` | Sampling temperature. |
| `top_p` | `number` | Top-p sampling value. |
| `stop` | `string[]` | Stop tokens. |
| `num_predict` | `integer` | Maximum number of tokens to generate. |
| `prompt_template` | `string \| fun(prefix: string, suffix: string): string` | Deprecated in this nested table; use top-level `prompt_template`. |
| `filetype_context` | `boolean` | Deprecated legacy option. |
