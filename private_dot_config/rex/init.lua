-- Rex config: herdr keymaps carried over. Prefix = ctrl+b (herdr default).
-- herdr workspace = Rex session.
local term = "com.superlogical.terminal"

-- herdr defaults behind the prefix
local herdr = {
  v = { "pane.split", { direction = "right" } },   -- split_vertical
  ["-"] = { "pane.split", { direction = "down" } }, -- split_horizontal
  h = { "pane.focus", { direction = "left" } },
  j = { "pane.focus", { direction = "down" } },
  k = { "pane.focus", { direction = "up" } },
  l = { "pane.focus", { direction = "right" } },
  tab = { "pane.focus_next" },
  ["shift+tab"] = { "pane.focus_previous" },
  z = { "pane.zoom" },
  r = { "client.mode.enter", { name = "resize" } },
  ["shift+p"] = { "pane.rename" },
  c = { "client.tab.new" },
  n = { "client.tab.next" },
  p = { "client.tab.previous" },
  ["shift+x"] = { "client.tab.close" },
  ["shift+t"] = { "client.tab.rename" },
  w = { "session.switch" },          -- workspace_picker
  ["shift+n"] = { "session.new" },   -- new_workspace
  ["shift+d"] = { "session.close" }, -- close_workspace
  ["shift+w"] = { "session.rename" },
  g = { "pane.go_to" },
  b = { "client.sidebar.toggle" },
  s = { "client.settings" },
  ["shift+r"] = { "client.config.reload" },
  ["shift+/"] = { "client.key_hints.show" }, -- ?
  ["ctrl+b"] = { "pane.send_key", { key = "ctrl+b" } },
  a = { "pane.view_activity" },       -- picker of panes by activity: blocked Claude first, all hosts
}
for key, b in pairs(herdr) do rex.bind("ctrl+b>" .. key, b[1], b[2]) end
for i = 1, 9 do rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i }) end

-- herdr resize_mode: h/j/k/l or arrows, escape leaves
for key, dir in pairs{ h = "left", j = "down", k = "up", l = "right",
                       left = "left", down = "down", up = "up", right = "right" } do
  rex.bind("resize/" .. key, "pane.resize", { direction = dir })
end

-- herdr kiyam.close-pane: prefix+x closes pane after confirm
rex.action{
  name = "close_pane_confirm",
  title = "Close Pane (confirm)",
  run = function(ctx)
    if rex.ui.pick{ title = "Close this pane?", items = { "No", "Yes" } } == "Yes" then
      rex.client.queue("pane.close")
    end
  end,
}
rex.bind("ctrl+b>x", "close_pane_confirm")

-- vim-herdr-navigation: ctrl+h/j/k/l moves between panes, but goes to (n)vim when it's
-- in front; nvim's after/plugin/herdr-navigation.lua hands back via `rex focus` at an edge.
local vims = { nvim = true, vim = true }
for key, dir in pairs{ h = "left", j = "down", k = "up", l = "right" } do
  rex.bind("ctrl+" .. key, function(ctx)
    local p = rex.block.call(term, "process", { block_id = ctx.block_id })
    local fg = p and p.foreground or {}
    if vims[fg.argv0] or vims[fg.name] then return false end
    rex.client.queue("pane.focus", { direction = dir })
    return true
  end)
end

-- herdr-hunk-diff: open hunk in a split beside the pane, in that pane's directory.
-- ponytail: "send review to agent" (prefix+S) not ported; hunk's own session/comment flow covers it.
local function hunk(name, title, key, argv)
  rex.action{
    name = name,
    title = title,
    run = function(ctx)
      local r = rex.block.call(term, "pwd", { block_id = ctx.block_id })
      local cwd = r and r.pwd and r.pwd:gsub("^file://[^/]*", "") or nil
      local _, err = rex.session.new_split{
        anchor_id = ctx.block_id, direction = "horizontal", side = "after", focus = true,
        layout = rex.layout.block{ flavor = term .. ".shell", options = { command = argv, cwd = cwd } },
      }
      if err ~= nil then error(err, 0) end
    end,
  }
  rex.bind("ctrl+b>" .. key, name)
end
hunk("hunk_review", "Hunk: Review Changes", "shift+h", { "hunk", "diff" })
hunk("hunk_review_commit", "Hunk: Review Last Commit", "shift+c", { "hunk", "show" })
hunk("hunk_review_staged", "Hunk: Review Staged", "shift+a", { "hunk", "diff", "--staged" })
