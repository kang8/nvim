vim.api.nvim_create_user_command('SpaceTo', function(opts)
  local char = opts.args
  vim.cmd(string.format('s/\\%%V /%s/g', char))
end, { range = true, nargs = 1 })

local function current_file_reference(opts)
  local home_path = vim.fn.expand('%:p:~')

  -- Check if called with a range (visual mode)
  if opts.range > 0 then
    local start_line = opts.line1
    local end_line = opts.line2

    if start_line == end_line then
      return string.format('@%s#L%d', home_path, start_line)
    else
      return string.format('@%s#L%d-%d', home_path, start_line, end_line)
    end
  end

  return string.format('@%s', home_path)
end

local agent_names = { claude = 'Claude', codex = 'Codex' }

local function herdr(args)
  local output = vim.fn.system(vim.list_extend({ 'herdr' }, args))
  if vim.v.shell_error ~= 0 then
    return nil
  end
  local ok, data = pcall(vim.json.decode, output)
  return ok and data.result or nil
end

local function select_agent(agents, display_name, callback)
  if #agents <= 1 then
    return callback(agents[1])
  end
  vim.ui.select(agents, {
    prompt = 'Pick ' .. display_name,
    format_item = function(a)
      return a.agent_name .. '  ' .. a.title
    end,
  }, callback)
end

-- Inside herdr kitty only sees the herdr window, but herdr reports which agent
-- each pane runs. Picks from the agents in the same herdr tab as this nvim.
local function pick_herdr_agent(target, display_name, callback)
  local current = herdr({ 'pane', 'current' })
  local list = herdr({ 'agent', 'list' })
  if not current or not list then
    return callback(nil)
  end

  local agents = {}
  for _, a in ipairs(list.agents) do
    if a.tab_id == current.pane.tab_id and agent_names[a.agent] and (target == 'agent' or a.agent == target) then
      table.insert(
        agents,
        { pane_id = a.pane_id, agent_name = agent_names[a.agent], title = a.terminal_title_stripped }
      )
    end
  end

  select_agent(agents, display_name, callback)
end

-- Runs on the Rex server: lists the foreground process of every other pane in this nvim's tab.
local rex_tab_processes = [[
local self = rex.args.self
local function contains(t, v)
  for _, x in ipairs(t) do if x == v then return true end end
end
local function walk(node, out)
  if not node then return end
  if node.block_id then table.insert(out, node.block_id) end
  if node.split then walk(node.split.before, out) walk(node.split.after, out) end
end
for _, w in ipairs(rex.session.view{}.windows) do
  local ids = {}
  for _, l in ipairs(w.layers or {}) do walk(l.layout, ids) end
  if contains(ids, self) then
    local found = {}
    for _, id in ipairs(ids) do
      local p = id ~= self and rex.block.call("com.superlogical.terminal", "process", { block_id = id })
      if p and p.foreground then
        table.insert(found, { block_id = id, argv0 = p.foreground.argv0, cwd = p.foreground.cwd })
      end
    end
    return found
  end
end
return {}
]]

-- Rex reports each pane's foreground process. Picks from the agents in the same Rex tab as this nvim.
local function pick_rex_agent(target, display_name, callback)
  local output = vim.fn.system({ 'rex', 'do', '-e', rex_tab_processes, 'self=' .. vim.env.REX_BLOCK, '--json' })
  local ok, procs = pcall(vim.json.decode, output)
  if vim.v.shell_error ~= 0 or not ok or type(procs) ~= 'table' then
    return callback(nil)
  end

  local agents = {}
  for _, p in ipairs(procs) do
    local name = p.argv0 and vim.fs.basename(p.argv0)
    if agent_names[name] and (target == 'agent' or name == target) then
      table.insert(
        agents,
        { block_id = p.block_id, agent_name = agent_names[name], title = vim.fn.fnamemodify(p.cwd or '', ':~') }
      )
    end
  end

  select_agent(agents, display_name, callback)
end

local function send_current_file_reference(opts, target, display_name)
  local format = current_file_reference(opts)

  local function deliver(win, send)
    if not win then
      -- Fallback: copy to clipboard when no matching window is found in tab
      vim.fn.setreg('+', format)
      vim.notify('Copied (no ' .. display_name .. ' window in tab): ' .. format, vim.log.levels.WARN)
      return
    end
    send(win)
    vim.notify('Sent to ' .. (win.agent_name or display_name) .. ': ' .. format)
  end

  if vim.env.HERDR_PANE_ID then
    pick_herdr_agent(target, display_name, function(agent)
      deliver(agent, function(a)
        vim.fn.system({ 'herdr', 'pane', 'send-text', a.pane_id, format .. ' ' })
        vim.fn.system({ 'herdr', 'agent', 'focus', a.pane_id })
      end)
    end)
    return
  end

  if vim.env.REX_BLOCK then
    pick_rex_agent(target, display_name, function(agent)
      deliver(agent, function(a)
        vim.system({ 'rex', 'send', '-b', a.block_id, format .. ' ' }, {}, function()
          vim.system({ 'rex', 'focus', a.block_id })
        end)
      end)
    end)
    return
  end

  require('kitty-agent-picker').pick({ target = target }, function(win)
    deliver(win, function(w)
      vim.fn.system({ 'kitty', '@', 'send-text', '--match', 'id:' .. w.id, format .. ' ' })
      vim.fn.system({ 'kitty', '@', 'focus-window', '--match', 'id:' .. w.id })
    end)
  end)
end

-- Copy selected lines in @File#L1-99 format and send to Claude window in Kitty
vim.api.nvim_create_user_command('CCLine', function(opts)
  send_current_file_reference(opts, 'claude', 'Claude')
end, { range = true })

-- Copy selected lines in @File#L1-99 format and send to Codex window in Kitty
vim.api.nvim_create_user_command('CodexLine', function(opts)
  send_current_file_reference(opts, 'codex', 'Codex')
end, { range = true })

-- Copy selected lines in @File#L1-99 format and send to Claude or Codex in Kitty
vim.api.nvim_create_user_command('AgentLine', function(opts)
  send_current_file_reference(opts, 'agent', 'Claude/Codex')
end, { range = true })
