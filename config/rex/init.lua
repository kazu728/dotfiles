rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })

rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("cmd+b", "client.sidebar.toggle")

local function focused_cwd()
  local p = rex.block.call("com.superlogical.terminal", "process", {})
  if p.foreground and p.foreground.cwd then
    return p.foreground.cwd
  end
  for _, a in ipairs(p.ancestors or {}) do
    if a.cwd then
      return a.cwd
    end
  end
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
      return rex.call("session.new_layer", {
        session_id = ctx.session_id,
        bounds = { 0, 0, 1, 1 },
        focus = true,
        layout = rex.layout.block({
          flavor = "com.superlogical.terminal.shell",
          options = { command = f.command, cwd = focused_cwd() },
        }),
      })
    end,
  })
  rex.bind("ctrl+b>alt+" .. f.key, f.name)
end

rex.action({
  name = "hunk_review_background",
  title = "hunk review (background)",
  run = function()
    rex.exec.start(
      { "/bin/zsh", "-lc", "codex exec --approve-for-me -c sandbox_workspace_write.network_access=true '$hunk-review'" },
      { cwd = focused_cwd(), detach = true }
    )
  end,
})
rex.bind("ctrl+b>alt+r", "hunk_review_background")
