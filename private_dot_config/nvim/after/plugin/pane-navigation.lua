-- Seamless <C-h/j/k/l> between Neovim splits and Rex panes: move between splits,
-- and at a split edge hand off to Rex (or herdr, the fallback multiplexer).
-- Other half: ~/.config/rex/init.lua. Lives in after/plugin to win over other mappings.
-- herdr part adapted from vim-herdr-navigation's editor/nvim.lua.

local function nav(wincmd, dir)
  local prev = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. wincmd)
  if vim.api.nvim_get_current_win() ~= prev then
    return -- moved within Neovim
  end
  local env = vim.env
  -- herdr is checked first because herdr running inside a Rex pane sets both variables,
  -- and the inner multiplexer has to win. Both target our own pane, not the focused one.
  if (env.HERDR_PANE_ID or "") ~= "" then
    local herdr = (env.HERDR_BIN_PATH or "") ~= "" and env.HERDR_BIN_PATH or "herdr"
    vim.fn.system({ herdr, "pane", "focus", "--direction", dir, "--pane", env.HERDR_PANE_ID })
  elseif (env.REX_BLOCK or "") ~= "" then
    vim.fn.system({ "rex", "focus", dir, "-s", env.REX_BLOCK })
  end
end

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  vim.keymap.set("n", "<C-" .. key .. ">", function()
    nav(key, dir)
  end, { silent = true, desc = "Navigate " .. dir .. " (vim/rex)" })
end
