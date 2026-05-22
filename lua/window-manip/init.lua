local M = {}

local Mode = {
  FOCUS  = "focus",
  RESIZE = "resize",
  SWAP   = "swap",
  MOVE   = "move",
}

local Dir = {
  TOP    = 1,
  RIGHT  = 2,
  BOTTOM = 3,
  LEFT   = 4,
}

local cfg = {
  keys = { left = "j", up = "i", down = "k", right = "l" },
  resize_step          = 5,
  vertical_resize_step = nil,
  horizontal_resize_step = nil,
}

function M.setup(opts)
  cfg = vim.tbl_deep_extend("force", cfg, opts or {})
end

local function pressed(c, char)
  return c == string.byte(char)
end

local function vertical_step()
  return cfg.vertical_resize_step or cfg.resize_step
end

local function horizontal_step()
  return cfg.horizontal_resize_step or cfg.resize_step
end

local function resize(count, dir)
  vim.cmd.wincmd({ args = {dir}, count = count })
end

local function resize_inc_height() resize(vertical_step(),   "+") end
local function resize_dec_height() resize(vertical_step(),   "-") end
local function resize_dec_width()  resize(horizontal_step(), "<") end
local function resize_inc_width()  resize(horizontal_step(), ">") end

local function swap_window(to_win)
  local cur_win = vim.api.nvim_get_current_win()
  local cur_buf = vim.api.nvim_get_current_buf()
  local to_buf  = vim.api.nvim_win_get_buf(to_win)
  vim.api.nvim_win_set_buf(cur_win, to_buf)
  vim.api.nvim_win_set_buf(to_win,  cur_buf)
  vim.api.nvim_set_current_win(to_win)
end

local function swap_to(direct)
  local from_win = vim.api.nvim_get_current_win()
  vim.cmd.wincmd(direct)
  local to_win = vim.api.nvim_get_current_win()
  vim.api.nvim_set_current_win(from_win)
  if to_win ~= from_win then
    swap_window(to_win)
  end
end

function M.has_neighbour(direction)
  local cur_pos = vim.fn.win_screenpos(vim.fn.winnr())
  if direction == Dir.TOP then
    return cur_pos[1] ~= 1
  elseif direction == Dir.LEFT then
    return cur_pos[2] ~= 1
  end
  local win_nr = vim.fn.winnr("$")
  while win_nr > 0 do
    local pos = vim.fn.win_screenpos(win_nr)
    win_nr = win_nr - 1
    if direction == Dir.RIGHT and (cur_pos[2] + vim.fn.winwidth(0)) < pos[2] then
      return true
    elseif direction == Dir.BOTTOM and (cur_pos[1] + vim.fn.winheight(0)) < pos[1] then
      return true
    end
  end
  return false
end

local function keys_msg(mode)
  local mode_hints = {
    [Mode.FOCUS]  = "(s:swap,m:move,r:resize,h:split,v:vsplit,(x,q):close)",
    [Mode.MOVE]   = "(s:swap,f:focus,r:resize,h:split,v:vsplit,(x,q):close)",
    [Mode.RESIZE] = "(s:swap,f:focus,m:move,=:equal)",
    [Mode.SWAP]   = "(f:focus,m:move,r:resize)",
  }
  return "[win " .. mode .. " mode]" .. (mode_hints[mode] or "")
end

local function focus_keys(c)
  if     pressed(c, cfg.keys.left)  then vim.cmd.wincmd("h")
  elseif pressed(c, cfg.keys.up)    then vim.cmd.wincmd("k")
  elseif pressed(c, cfg.keys.down)  then vim.cmd.wincmd("j")
  elseif pressed(c, cfg.keys.right) then vim.cmd.wincmd("l")
  elseif pressed(c,"x") or pressed(c,"q") then vim.cmd.close()
  elseif pressed(c,"v") then vim.cmd.vsplit()
  elseif pressed(c,"h") then vim.cmd.split()
  end
end

local function swap_keys(c)
  if     pressed(c, cfg.keys.left)  then swap_to("h")
  elseif pressed(c, cfg.keys.up)    then swap_to("k")
  elseif pressed(c, cfg.keys.down)  then swap_to("j")
  elseif pressed(c, cfg.keys.right) then swap_to("l")
  end
end

local function resize_keys(c)
  if pressed(c, cfg.keys.left) then
    if M.has_neighbour(Dir.RIGHT) then
      resize_dec_width()
    else
      vim.cmd.wincmd("h") ; resize_dec_width() ; vim.cmd.wincmd("l")
    end
  elseif pressed(c, cfg.keys.up) then
    if M.has_neighbour(Dir.BOTTOM) then
      resize_dec_height()
    else
      vim.cmd.wincmd("k") ; resize_dec_height() ; vim.cmd.wincmd("j")
    end
  elseif pressed(c, cfg.keys.down) then
    if M.has_neighbour(Dir.BOTTOM) then
      resize_inc_height()
    else
      vim.cmd.wincmd("k") ; resize_inc_height() ; vim.cmd.wincmd("j")
    end
  elseif pressed(c, cfg.keys.right) then
    if M.has_neighbour(Dir.RIGHT) then
      resize_inc_width()
    else
      vim.cmd.wincmd("h") ; resize_inc_width() ; vim.cmd.wincmd("l")
    end
  elseif pressed(c,"=") then vim.cmd.wincmd("=")
  elseif pressed(c,"_") then vim.cmd.wincmd("_")
  end
end

local function move_keys(c)
  local old_equalalways = vim.o.equalalways
  vim.o.equalalways = false
  if     pressed(c, cfg.keys.left)  then vim.cmd.wincmd("H")
  elseif pressed(c, cfg.keys.up)    then vim.cmd.wincmd("K")
  elseif pressed(c, cfg.keys.down)  then vim.cmd.wincmd("J")
  elseif pressed(c, cfg.keys.right) then vim.cmd.wincmd("L")
  elseif pressed(c,"x") or pressed(c,"q") then vim.cmd.close()
  elseif pressed(c,"v") then vim.cmd.vsplit()
  elseif pressed(c,"h") then vim.cmd.split()
  end
  vim.o.equalalways = old_equalalways
end

function M.start(mode, one_time)
  local win_mode = mode
  while true do
    vim.api.nvim_echo({{ keys_msg(win_mode), "" }}, false, {})
    local c = vim.fn.getchar()
    if     pressed(c,"s") then win_mode = Mode.SWAP
    elseif pressed(c,"m") then win_mode = Mode.MOVE
    elseif pressed(c,"r") then win_mode = Mode.RESIZE
    elseif pressed(c,"f") then win_mode = Mode.FOCUS
    elseif pressed(c, "\27") then break
    else
      if     win_mode == Mode.FOCUS  then focus_keys(c)
      elseif win_mode == Mode.SWAP   then swap_keys(c)
      elseif win_mode == Mode.RESIZE then resize_keys(c)
      elseif win_mode == Mode.MOVE   then move_keys(c)
      end
    end
    if one_time then break end
    vim.cmd.redraw()
  end
  vim.cmd.redraw()
  vim.api.nvim_echo({}, false, {})
end

return M
