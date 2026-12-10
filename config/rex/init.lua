local terminal = "com.superlogical.terminal"

local function cwd_of(block_id)
  local p = rex.block.call(terminal, "process", { block_id = block_id })
  if p.foreground and p.foreground.cwd then
    return p.foreground.cwd
  end
  for _, a in ipairs(p.ancestors or {}) do
    if a.cwd then
      return a.cwd
    end
  end
end

local function open_float(ctx, command, bounds)
  return rex.session.new_layer({
    bounds = bounds or { 0, 0, 1, 1 },
    focus = true,
    layout = rex.layout.block({
      flavor = "com.superlogical.terminal.shell",
      options = { command = command, cwd = cwd_of(ctx.block_id) },
    }),
  })
end

local floats = {
  { key = "g", name = "float_lazygit", title = "lazygit", command = { "lazygit" } },
  { key = "d", name = "float_hunk_diff", title = "hunk diff", command = { "hunk", "diff", "--watch" } },
  { key = "s", name = "float_hunk_staged", title = "hunk staged diff", command = { "hunk", "diff", "--staged", "--watch" } },
}

for _, f in ipairs(floats) do
  rex.action({
    name = f.name,
    title = f.title,
    run = function(ctx)
      return open_float(ctx, f.command)
    end,
  })
  rex.bind("ctrl+b>alt+" .. f.key, f.name)
end

local function rect_of(node, block_id)
  if node.block_id == block_id then
    return node.rect
  elseif node.split then
    return rect_of(node.split.before, block_id) or rect_of(node.split.after, block_id)
  end
end

local function tab_of(ctx)
  for _, window in ipairs(rex.session.view({}).windows) do
    local tab = { blocks = {} }
    for _, layer in ipairs(window.layers) do
      for _, block in ipairs(layer.blocks) do
        tab.blocks[#tab.blocks + 1] = block.block_id
      end
      tab.pane_rect = tab.pane_rect or rect_of(layer.layout, ctx.block_id)
    end
    if tab.pane_rect then
      return tab
    end
  end
  error("no tab holds this pane", 0)
end

local function latest_doc(tab)
  local argv = { os.getenv("HOME") .. "/.config/rex/agent-docs" }
  for _, block_id in ipairs(tab.blocks) do
    argv[#argv + 1] = cwd_of(block_id)
    local status = rex.block.call(terminal, "program_status", { block_id = block_id })
    for _, record in ipairs(status.records) do
      argv[#argv + 1] = tostring(record.owner.pid)
    end
  end
  local r, err = rex.exec(argv, { timeout = 10 })
  if r == nil then
    error(err, 0)
  end
  return r.stdout:match("[^\n]+")
end

rex.action({
  name = "read_latest_doc",
  title = "Read Latest Document",
  description = "Open the newest document the agents in this tab wrote in pagecat, over this pane",
  run = function(ctx)
    local tab = tab_of(ctx)
    local path = latest_doc(tab)
    if not path then
      error("no document was written in this tab lately", 0)
    end
    return open_float(ctx, { "pagecat", path }, tab.pane_rect)
  end,
})
rex.bind("ctrl+b>alt+m", "read_latest_doc")
