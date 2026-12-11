-- Set leader early to avoid remap issues
vim.g.mapleader = " "

-- Basic settings
vim.opt.number = true                              -- Line numbers
vim.opt.relativenumber = true                      -- Relative line numbers
vim.opt.cursorline = true                          -- Highlight current line
vim.opt.scrolloff = 20                             -- Keep 20 lines above/below cursor 

-- Indentation
vim.opt.tabstop = 2                                -- Tab width
vim.opt.shiftwidth = 2                             -- Indent width
vim.opt.softtabstop = 2                            -- Soft tab stop
vim.opt.expandtab = true                           -- Use spaces instead of tabs
vim.opt.smartindent = true                         -- Smart auto-indenting

-- Search settings
vim.opt.ignorecase = true                          -- Case insensitive search
vim.opt.smartcase = true                           -- Case sensitive if uppercase in search
vim.opt.hlsearch = true                            -- Highlight search results 
vim.opt.incsearch = true                           -- Show matches as you type

-- Visual settings
vim.opt.termguicolors = true                       -- Enable 24-bit colors
vim.opt.signcolumn = "yes"                         -- Always show sign column
vim.opt.showmatch = true                           -- Highlight matching brackets
vim.opt.matchtime = 2                              -- How long to show matching bracket
vim.opt.completeopt = "menuone,noinsert,noselect"  -- Completion options 
vim.opt.conceallevel = 0                           -- Don't hide markup, show all text as is
vim.opt.concealcursor = ""                         -- Don't hide cursor line markup 
vim.opt.synmaxcol = 300                            -- Syntax highlighting limit 


-- File handling
vim.opt.backup = false                             -- Don't create backup files
vim.opt.writebackup = false                        -- Don't create backup before writing
vim.opt.swapfile = false                           -- Don't create swap files
vim.opt.undofile = true                            -- Persistent undo (safety net for auto-save)
vim.opt.updatetime = 300                           -- Faster completion
vim.opt.timeoutlen = 500                           -- Key timeout duration
vim.opt.ttimeoutlen = 0                            -- Key code timeout
vim.opt.autoread = true                            -- Auto reload files changed outside vim
vim.opt.autowrite = false                          -- Don't auto save

-- Behavior settings
vim.opt.backspace = "indent,eol,start"             -- Better backspace behavior
vim.opt.mouse = "a"                                -- Enable mouse support

-- Highlight yanked text
local highlight_group = vim.api.nvim_create_augroup("HighlightYank", { clear = true })
vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
  group = highlight_group,
  callback = function()
    vim.hl.hl_op({ higroup = "Visual", timeout = 200 })
  end,
})

-- Shorthand 
local map = function(mode, lhs, rhs, opts)
  vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { noremap = true, silent = true }, opts or {}))
end

-- Toggle quickfix window
local function toggle_quickfix()
  local qf_exists = false
  for _, win in pairs(vim.fn.getwininfo()) do
    if win.quickfix == 1 then
      qf_exists = true
      break
    end
  end

  if qf_exists then
    vim.cmd("cclose")
  else
    vim.cmd("copen")
  end
end

------------------------------------------------------------------------------
-- KEYMAPS
------------------------------------------------------------------------------

-- Disabled default keymaps
map("n", "L", "<Nop>")
map("n", "<C-,>", "<Nop>")
map("n", "<C-v>", "<Nop>")
map("n", "<C-Tab>", ":tabnext<CR>", { desc = "next tab" })


-- Navigation between windows
for _, mode in ipairs({ "n", "v" }) do
  map(mode, "<C-h>", "<C-w>h", { desc = "Move to left window" })
  map(mode, "<C-j>", "<C-w>j", { desc = "Move to window below" })
  map(mode, "<C-k>", "<C-w>k", { desc = "Move to window above" })
  map(mode, "<C-l>", "<C-w>l", { desc = "Move to right window" })

  -- Move windows (splits) around with Shift + Ctrl
  map(mode, "<C-S-h>", "<C-w>H", { desc = "Move window to the far left" })
  map(mode, "<C-S-j>", "<C-w>J", { desc = "Move window to the bottom" })
  map(mode, "<C-S-k>", "<C-w>K", { desc = "Move window to the top" })
  map(mode, "<C-S-l>", "<C-w>L", { desc = "Move window to the far right" })
end


-- Default movements
map("n", "<C-a>", "^") -- start of line (first non-blank)
map("n", "<C-e>", "$") -- end of line
map("v", "<C-a>", "^") -- start of line (first non-blank)
map("v", "<C-e>", "$") -- end of line
map("o", "<C-a>", "^") -- operator-pending: start of line
map("o", "<C-e>", "$") -- operator-pending: end of line

-- Window Resizing
map("n", "<D-Down>", ":resize +6<CR>")           -- Increase window height
map("n", "<D-Up>", ":resize -6<CR>")             -- Decrease window height
map("n", "<D-Left>", ":vertical resize +6<CR>")  -- Increase window width
map("n", "<D-Right>", ":vertical resize -6<CR>") -- Decrease window width

-- Buffer Navigation
map("n", "Å", ":b#<CR>")

local function go_to_definition_without_node_modules()
  vim.lsp.buf.definition({
    on_list = function(options)
      local items = vim.tbl_filter(function(item)
        local filename = (item.filename or ""):gsub("\\", "/")
        return not filename:find("/node_modules/", 1, true)
      end, options.items)

      if #items == 0 then
        vim.notify("No project definition found", vim.log.levels.INFO)
        return
      end

      vim.fn.setqflist({}, " ", { title = options.title, items = items })
      if #items == 1 then
        vim.cmd("cc 1")
      else
        vim.cmd("botright copen")
      end
    end,
  })
end

map("n", "<C-G>", go_to_definition_without_node_modules, { desc = "Go to definition" })

map("n", "Ö", "<cmd>BufferLineCyclePrev<CR>", { desc = "Previous buffer" })
map("n", "Ä", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })
map("n", "<leader>b", "<cmd>BufferLinePick<CR>", { desc = "Pick buffer" })

-- Search
map("n", "*", "*N")                                                                   -- Search word without moving cursor
map("n", "/", ":noh<CR>/")                                                            -- Reset highlight on new search
map("n", "<leader>rn", ":%s/<c-r><c-w>/<c-r><c-w>/g<Left><Left>", { silent = false }) -- Find and replace word under cursor
map("v", "<leader>rn", '"zy:%s/<C-r>z/<C-r>z/g<Left><Left>', { silent = false })      -- Find and replace visual selection

-- Scroll and Navigation
map("n", "<PageUp>", "<C-u>")
map("n", "<PageDown>", "<C-d>")

-- Selection
map("n", "vie", "maggVG")    -- Select entire file
map("n", "yie", "maggVGy`a") -- Yank entire file
map("n", "ö", "<C-v>")       -- Visual block mode

-- Editing
map("v", "J", ":m '>+1<CR>gv=gv")  -- Move selected lines down
map("v", "K", ":m '<-2<CR>gv=gv")  -- Move selected lines up
map("n", "<leader>u", "mzu'z")     -- Undo keeping cursor position
map("n", "<leader>U", "mz<C-r>'z") -- Redo keeping cursor position
map("x", "<leader>p", '"_dP')      -- Paste without yanking

-- Clipboard Integration
map("v", "<D-c>", '"*y') -- Copy to system clipboard
map("v", "<C-c>", '"*y') -- Copy to system clipboard "Ghostty"
map("n", "<D-v>", '"*p') -- Paste from system clipboard
map("v", "<D-v>", '"*p') -- Paste from system clipboard in visual mode

-- Backspace Behavior
map("i", "<C-BS>", "<C-W>")                     -- Control-Backspace in insert mode
map("c", "<C-BS>", "<C-W>", { silent = false }) -- Control-Backspace in command mode

-- Diagnostics
map("n", "<space>e", vim.diagnostic.open_float, { desc = "Show diagnostics" })

-- Terminal
map("t", "<Esc>", "<C-\\><C-n>") -- Exit terminal mode

-- Reset current terminal: closes this terminal buffer and opens a fresh one in cwd
vim.api.nvim_create_user_command("Treset", function()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype ~= "terminal" then
    vim.notify("Not in a terminal buffer", vim.log.levels.WARN)
    return
  end
  -- Get the toggleterm number if it's a toggleterm buffer
  local term_id = vim.b[buf].toggle_number
  vim.cmd("bdelete! " .. buf)
  if term_id then
    vim.cmd(term_id .. "ToggleTerm")
  else
    vim.cmd("ToggleTerm")
  end
end, { desc = "Reset current terminal (reopen in cwd)" })

vim.api.nvim_create_autocmd("TermOpen", {
  pattern = "*",
  callback = function(args)
    local buf = args.buf
    local name = vim.api.nvim_buf_get_name(buf)

    -- If it's LazyGit (or any command with 'lazygit' in the path)
    if name:lower():match("lazygit") then
      -- Let <Esc> behave normally in lazygit terminal
      vim.keymap.set("t", "<Esc>", "<Esc>", { buf = buf })
    end
  end,
})

-- Quickfix List Navigation
map("n", "<A-Down>", ":cnext<CR>")
map("n", "<A-Up>", ":cprev<CR>")
map("n", "<leader>q", toggle_quickfix) -- Toggle quickfix window

-- Current file/path utils
map("n", "<F18>", ":cd %:h<CR><cmd>echo getcwd()<CR>")
map("n", "<leader>cc", ":let @+ = expand('%:h')<CR>")

-- Run Python in terminal
map("n", "<A-a>", ':TermExec cmd="python %:p" dir=%:h size=10 direction=horizontal<CR>')

vim.api.nvim_create_user_command("Format", function()
  require("conform").format({ lsp_format = "fallback" })
end, { desc = "Format current buffer" })

--function for adding missing imports in ts
local function ts_add_missing_imports_and_format(opts)
  opts = opts or {}
  local bufnr = vim.api.nvim_get_current_buf()
  local encoding_client = vim.lsp.get_clients({ bufnr = bufnr })[1]
  local range_params = vim.lsp.util.make_range_params(0, encoding_client and encoding_client.offset_encoding or "utf-16")

  local params = {
    textDocument = range_params.textDocument,
    range = range_params.range,
    context = { only = { "source.addMissingImports.ts" }, diagnostics = {} }
  }

  -- One combined reply for all attached servers, so servers that don't offer
  -- the action (e.g. eslint) can't trigger a false "nothing to add".
  vim.lsp.buf_request_all(bufnr, "textDocument/codeAction", params, function(results)
    local client, action
    for client_id, response in pairs(results) do
      if response.result and not vim.tbl_isempty(response.result) then
        client = vim.lsp.get_client_by_id(client_id)
        action = response.result[1]
        break
      end
    end

    if not client or not action then
      -- Silence when called with a bang (e.g., :cdo AddImports!)
      if not opts.bang then
        -- Also dedupe in case you trigger it repeatedly in one session
        vim.notify_once("No missing imports to add", vim.log.levels.INFO)
      end
      return
    end

    if action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end

    -- A CodeAction carries its command as a table; a bare Command is the action itself.
    local command = type(action.command) == "table" and action.command
      or (type(action.command) == "string" and action)
      or nil
    if command then
      client:request_sync("workspace/executeCommand", command, 1000, bufnr)
    end

    vim.defer_fn(function()
      vim.lsp.buf.format({ async = false })
    end, 100)
  end)
end

-- Add bang support so :AddImports! is "quiet"
vim.api.nvim_create_user_command("AddImports", ts_add_missing_imports_and_format, { bang = true })
vim.keymap.set("n", "<Leader>i", ts_add_missing_imports_and_format, { desc = "Add missing imports" })

vim.keymap.set("n", "<leader>oc", function()
  local path = vim.fn.expand("%:.") -- relative to current working directory
  vim.fn.setreg("+", "@" .. path)
  vim.notify("Copied: @" .. path)
end, { desc = "Copy @cwd-relative file path" })
