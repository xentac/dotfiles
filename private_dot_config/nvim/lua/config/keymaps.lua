-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Open a new tmux window with Claude Code in the vault, with the current note
-- already read, so the session starts from the note.
local vault = vim.fs.normalize("~/Documents/Obsidian Vault")

vim.keymap.set("n", "<leader>ac", function()
  if vim.env.TMUX == nil then
    vim.notify("Ask Claude: Neovim is not running inside tmux", vim.log.levels.WARN)
    return
  end
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or file:sub(1, #vault + 1) ~= vault .. "/" then
    vim.notify("Ask Claude: this buffer is not a note in the vault", vim.log.levels.WARN)
    return
  end
  local rel = file:sub(#vault + 2)
  local prompt = string.format('Read @"%s", then wait for my question.', rel)
  -- Separate arguments: tmux runs claude directly, with no shell, so the
  -- quotes and spaces in the prompt need no escaping.
  vim.system({ "tmux", "new-window", "-c", vault, "-n", "claude", "claude", prompt }, {}, function(out)
    if out.code ~= 0 then
      vim.schedule(function()
        vim.notify("Ask Claude: tmux failed: " .. (out.stderr or ""), vim.log.levels.ERROR)
      end)
    end
  end)
end, { desc = "Ask Claude about this note" })
