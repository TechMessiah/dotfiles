local M = {}

local prose_fts = {
  markdown = true,
  text = true,
  fountain = true,
}

local cache = {}
local pending = {}

function M.is_prose(ft)
  return prose_fts[ft or vim.bo.filetype] == true
end

local function is_markdown(ft)
  return ft == "markdown" or ft:find("^markdown%.") ~= nil
end

local function count_file(path)
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    return 0
  end
  local n = 0
  for _, line in ipairs(lines) do
    for _ in line:gmatch("%S+") do
      n = n + 1
    end
  end
  return n
end

local function find_root(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    return nil
  end
  local dir = vim.fs.dirname(name)
  for _, marker in ipairs({ "manuscript", "Manuscripts", "Books" }) do
    local found = vim.fs.find(marker, { upward = true, path = dir, type = "directory" })
    if found[1] then
      return found[1]
    end
  end
  local ft = vim.bo[buf].filetype
  if ft == "fountain" or name:match("%.fountain$") then
    return dir
  end
  return nil
end

local function refresh(root)
  if pending[root] then
    return
  end
  pending[root] = true
  vim.schedule(function()
    pending[root] = nil
    local files = vim.fs.find(function(name)
      return name:match("%.md$") or name:match("%.fountain$") or name:match("%.txt$")
    end, { path = root, type = "file", limit = 400 })
    local total = 0
    for _, path in ipairs(files) do
      total = total + count_file(path)
    end
    cache[root] = total
    vim.cmd("redrawstatus")
  end)
end

function M.status()
  if not M.is_prose() then
    return ""
  end
  local wc = vim.fn.wordcount()
  local n = wc.visual_words or wc.words
  local label = n .. "w"
  local root = find_root(vim.api.nvim_get_current_buf())
  if root then
    if cache[root] == nil then
      refresh(root)
    else
      label = label .. " / " .. cache[root] .. "w"
    end
  end
  return label
end

local function apply_prose(buf, win)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  vim.bo[buf].spelllang = "en_us"
  vim.bo[buf].spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add"
  vim.bo[buf].textwidth = 0
  if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
    vim.api.nvim_set_option_value("spell", true, { win = win })
    vim.api.nvim_set_option_value("wrap", true, { win = win })
    vim.api.nvim_set_option_value("linebreak", true, { win = win })
    -- render-markdown owns conceallevel for markdown. Forcing 2 here hides
    -- headings and lists, which is why the column looked fountain-only.
    if not is_markdown(vim.bo[buf].filetype) then
      vim.api.nvim_set_option_value("conceallevel", 2, { win = win })
    end
    local column = M.column_win()
    if column and win == column then
      M.apply_writing_numbers()
    else
      vim.api.nvim_set_option_value("number", false, { win = win })
      vim.api.nvim_set_option_value("relativenumber", false, { win = win })
    end
  end
  local opts = { buffer = buf, silent = true }
  vim.keymap.set({ "n", "x" }, "j", "gj", opts)
  vim.keymap.set({ "n", "x" }, "k", "gk", opts)
  vim.keymap.set({ "n", "x" }, "0", "g0", opts)
  vim.keymap.set({ "n", "x" }, "^", "g^", opts)
  vim.keymap.set({ "n", "x" }, "$", "g$", opts)
end

local hidden_wins = {}
local saved_fillchars = nil
local saved_main = nil

local function without_verts(fillchars)
  local kept = {}
  for item in vim.gsplit(fillchars, ",", { plain = true, trimempty = true }) do
    local name = item:match("^%s*([^:]+)")
    if not (name and name:find("^vert")) then
      kept[#kept + 1] = item
    end
  end
  for _, name in ipairs({ "vert", "vertleft", "vertright", "verthoriz" }) do
    kept[#kept + 1] = name .. ": "
  end
  return table.concat(kept, ",")
end

local function hide_global_separators()
  if saved_fillchars == nil then
    saved_fillchars = vim.o.fillchars
  end
  vim.o.fillchars = without_verts(vim.o.fillchars)
  -- fg omitted draws the separator in the terminal default, which is white
  -- on this transparent colorscheme. A space glyph is what actually removes it.
  vim.api.nvim_set_hl(0, "WinSeparator", { fg = "NONE", bg = "NONE" })
  vim.api.nvim_set_hl(0, "VertSplit", { fg = "NONE", bg = "NONE" })
end

local function restore_global_separators()
  if saved_fillchars ~= nil then
    vim.o.fillchars = saved_fillchars
    saved_fillchars = nil
  end
  vim.api.nvim_set_hl(0, "WinSeparator", { bg = "NONE" })
  vim.api.nvim_set_hl(0, "VertSplit", { bg = "NONE" })
end

local function hide_separators(win)
  if hidden_wins[win] or not vim.api.nvim_win_is_valid(win) then
    return
  end
  hidden_wins[win] = {
    fillchars = vim.api.nvim_get_option_value("fillchars", { win = win }),
    winhighlight = vim.api.nvim_get_option_value("winhighlight", { win = win }),
  }
  vim.api.nvim_set_option_value("fillchars", without_verts(hidden_wins[win].fillchars), { win = win })
  vim.api.nvim_set_option_value(
    "winhighlight",
    "WinSeparator:WritingColumnSeparator,VertSplit:WritingColumnSeparator",
    { win = win }
  )
end

local function restore_separators()
  for win, saved in pairs(hidden_wins) do
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_set_option_value("fillchars", saved.fillchars, { win = win })
      vim.api.nvim_set_option_value("winhighlight", saved.winhighlight, { win = win })
    end
    hidden_wins[win] = nil
  end
end

function M.sync_column_separators()
  local ok, state = pcall(require, "no-neck-pain.state")
  if ok and state.enabled then
    hide_global_separators()
    local win = state:get_side_id("curr") or vim.api.nvim_get_current_win()
    if saved_main == nil and vim.api.nvim_win_is_valid(win) then
      saved_main = {
        win = win,
        signcolumn = vim.api.nvim_get_option_value("signcolumn", { win = win }),
        foldcolumn = vim.api.nvim_get_option_value("foldcolumn", { win = win }),
        statuscolumn = vim.api.nvim_get_option_value("statuscolumn", { win = win }),
        number = vim.api.nvim_get_option_value("number", { win = win }),
        relativenumber = vim.api.nvim_get_option_value("relativenumber", { win = win }),
      }
    end
    if saved_main and vim.api.nvim_win_is_valid(saved_main.win) then
      vim.api.nvim_set_option_value("signcolumn", "no", { win = saved_main.win })
      vim.api.nvim_set_option_value("foldcolumn", "0", { win = saved_main.win })
    end
    for _, tabwin in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      hide_separators(tabwin)
    end
    M.apply_writing_numbers()
    M.format_markdown_column()
    return
  end
  restore_separators()
  restore_global_separators()
  if saved_main and vim.api.nvim_win_is_valid(saved_main.win) then
    local win = saved_main.win
    vim.api.nvim_set_option_value("signcolumn", saved_main.signcolumn, { win = win })
    vim.api.nvim_set_option_value("foldcolumn", saved_main.foldcolumn, { win = win })
    vim.api.nvim_set_option_value("statuscolumn", saved_main.statuscolumn, { win = win })
    vim.api.nvim_set_option_value("number", saved_main.number, { win = win })
    vim.api.nvim_set_option_value("relativenumber", saved_main.relativenumber, { win = win })
    if saved_main.conceallevel ~= nil then
      vim.api.nvim_set_option_value("conceallevel", saved_main.conceallevel, { win = win })
      vim.api.nvim_set_option_value("concealcursor", saved_main.concealcursor, { win = win })
    end
  end
  saved_main = nil
end

-- Session preference for the writing column only. Code windows never read this.
M.writing_numbers = true

local number_hl = "WinSeparator:WritingColumnSeparator,VertSplit:WritingColumnSeparator,LineNr:WritingLineNr,CursorLineNr:WritingLineNr"
local number_hl_off = "WinSeparator:WritingColumnSeparator,VertSplit:WritingColumnSeparator"

function M.column_win()
  local ok, state = pcall(require, "no-neck-pain.state")
  if not (ok and state.enabled) then
    return nil
  end
  local win = state:get_side_id("curr")
  if win and vim.api.nvim_win_is_valid(win) then
    return win
  end
  return nil
end

function M.apply_writing_numbers()
  local win = M.column_win()
  if not win then
    return
  end
  if saved_main and saved_main.win == win and saved_main.statuscolumn == nil then
    saved_main.statuscolumn = vim.api.nvim_get_option_value("statuscolumn", { win = win })
    saved_main.number = vim.api.nvim_get_option_value("number", { win = win })
    saved_main.relativenumber = vim.api.nvim_get_option_value("relativenumber", { win = win })
  end
  if M.writing_numbers then
    -- numberwidth pads the left of the digits. The gap before the text is the
    -- spaces after %l in this window-local statuscolumn. %s keeps the sign
    -- column so markdown heading and list marks still render.
    local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    local spec = is_markdown(ft) and "%s%=%l    " or "%=%l    "
    vim.api.nvim_set_option_value("statuscolumn", spec, { win = win })
    vim.api.nvim_set_option_value("number", true, { win = win })
    vim.api.nvim_set_option_value("relativenumber", false, { win = win })
    vim.api.nvim_set_option_value("winhighlight", number_hl, { win = win })
  else
    vim.api.nvim_set_option_value("statuscolumn", "", { win = win })
    vim.api.nvim_set_option_value("number", false, { win = win })
    vim.api.nvim_set_option_value("relativenumber", false, { win = win })
    vim.api.nvim_set_option_value("winhighlight", number_hl_off, { win = win })
  end
end

function M.format_markdown_column()
  local win = M.column_win()
  if not win then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  if not is_markdown(vim.bo[buf].filetype) then
    return
  end
  if saved_main and saved_main.win == win and saved_main.conceallevel == nil then
    saved_main.conceallevel = vim.api.nvim_get_option_value("conceallevel", { win = win })
    saved_main.concealcursor = vim.api.nvim_get_option_value("concealcursor", { win = win })
  end
  vim.api.nvim_set_option_value("conceallevel", 3, { win = win })
  vim.api.nvim_set_option_value("concealcursor", "", { win = win })
  vim.api.nvim_set_option_value("signcolumn", "yes:1", { win = win })
  if vim.fn.exists(":SoftPencil") == 2 then
    vim.api.nvim_win_call(win, function()
      vim.cmd("SoftPencil")
    end)
  end
  local ok, render = pcall(require, "render-markdown")
  if ok then
    vim.api.nvim_win_call(win, function()
      render.buf_enable()
    end)
  end
end

function M.toggle_writing_numbers()
  if not M.column_win() then
    return
  end
  M.writing_numbers = not M.writing_numbers
  M.apply_writing_numbers()
end

function M.setup()
  vim.fn.mkdir(vim.fn.stdpath("config") .. "/spell", "p")
  vim.api.nvim_set_hl(0, "WritingLineNr", { fg = "#2c323c" })
  vim.api.nvim_create_autocmd("ColorScheme", {
    callback = function()
      vim.api.nvim_set_hl(0, "WritingLineNr", { fg = "#2c323c" })
    end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    pattern = { "markdown", "text", "fountain" },
    callback = function(ev)
      local win = vim.api.nvim_get_current_win()
      vim.schedule(function()
        apply_prose(ev.buf, win)
      end)
    end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "no-neck-pain",
    callback = function()
      vim.schedule(function()
        M.sync_column_separators()
      end)
    end,
  })
  vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
    pattern = { "*.md", "*.markdown", "*.txt", "*.fountain" },
    callback = function(ev)
      local root = find_root(ev.buf)
      if root then
        refresh(root)
      end
      local win = M.column_win()
      if not win or vim.api.nvim_get_current_win() ~= win or vim.api.nvim_win_get_buf(win) ~= ev.buf then
        return
      end
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) and M.column_win() == win then
          apply_prose(ev.buf, win)
          M.format_markdown_column()
        end
      end)
    end,
  })
end

return M
