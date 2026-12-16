require "nvchad.mappings"
require "multicursor"

-- add yours here

local map = vim.keymap.set
local unmap = vim.keymap.del
local ls = require "luasnip"

-- map("n", ";", ":", { desc = "CMD enter command mode" })

-- map("i", "jk", "<ESC>")

map("n", "<leader>q", "<cmd>wincmd q<cr>", { desc = "Close current window" })

unmap({ "n", "t" }, "<A-h>")
map({ "n", "t" }, "<A-f>", function()
  require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
end, { desc = "terminal toggleable horizontal term" })

-- Keyboard users
-- vim.keymap.set("n", "<C-t>", function()
--   require("menu").open "default"
-- end, {})

-- mouse users + nvimtree users!
vim.keymap.set({ "n", "v" }, "<RightMouse>", function()
  require("menu.utils").delete_old_menus()

  vim.cmd.exec '"normal! \\<RightMouse>"'

  -- clicked buf
  local buf = vim.api.nvim_win_get_buf(vim.fn.getmousepos().winid)
  local options = vim.bo[buf].ft == "NvimTree" and "nvimtree" or "default"

  require("menu").open(options, { mouse = true })
end, {})

-- nvimtree
map("n", "<C-t>", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle NvimTree" })

-- treesitter
map({ "n", "v" }, "<A-o>", function()
  vim.treesitter.select('parent')
end)

unmap("n", "<A-i>")

map({ "n", "v" }, "<A-o>", function()
  vim.treesitter.select('parent')
end)

map({ "n", "v" }, "<A-i>", function()
  vim.treesitter.select('child')
end)

map({ "n", "v" }, "<A-n>", function()
  local node = vim.treesitter.get_node()
  if node == nil then return end

  local next_node
  local mode = vim.api.nvim_get_mode().mode

  if next_node == nil then
    local parent = node

    while parent ~= nil do
      next_node = parent:next_named_sibling()

      if next_node ~= nil then
        local range = vim.treesitter.get_range(next_node, nil, nil)
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
        vim.api.nvim_win_set_cursor(0, {
          range[1] + 1, range[2]
        })

        if mode == "V" or mode == "v" then
          vim.treesitter.select('parent')
        end

        break
      end

      parent = parent:parent()
    end
  else
    vim.treesitter.select('next')
    if mode ~= "V" or mode ~= "v" then
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    end
  end
end)

map({ "n", "v" }, "<A-p>", function()
  local node = vim.treesitter.get_node()
  if node == nil then return end

  local prev_node = node:next_named_sibling()
  local mode = vim.api.nvim_get_mode().mode

  if prev_node == nil then
    local parent = node

    while parent ~= nil do
      prev_node = parent.prev_named_sibling(parent)

      if prev_node ~= nil then
        local range = vim.treesitter.get_range(prev_node, nil, nil)
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
        vim.api.nvim_win_set_cursor(0, {
          range[1] + 1, range[2]
        })

        if mode == "V" or mode == "v" then
          vim.treesitter.select('parent')
        end
        break
      end

      parent = parent.parent(parent)
    end
  else
    vim.treesitter.select('prev')
    if mode ~= "V" or mode ~= "v" then
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    end
  end
end)

-- Clear multi cursor
map("n", "m", function()
  local ns = vim.api.nvim_create_namespace "nvim.multicursor"
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
end)

map("n", "]c", function()
  vim.cmd "normal! ]C"
end)

map("n", "[c", function()
  vim.cmd "normal! [C"
end)

-- stylua: ignore start
map("n", "q=", function() MultiCursor.actions.toggle_follow() end, { desc = "Cursors: toggle follow" })
map({ "n", "x" }, "gQ", function() MultiCursor.actions.restore() end, { desc = "Cursors: restore" })
map({ "n", "x", "o" }, "<S-Right>", function() MultiCursor.actions.jump_next(1) end, { desc = "Cursors: jump next" })
map({ "n", "x", "o" }, "<S-Left>", function() MultiCursor.actions.jump_next(-1) end, { desc = "Cursors: jump previous" })
map("n", { "<S-Down>", "<C-S-j>" }, function() MultiCursor.actions.line_add(1) end, { desc = "Cursors: add below" })
map("n", { "<S-Up>", "<C-S-k>" }, function() MultiCursor.actions.line_add(-1) end, { desc = "Cursors: add above" })
map({ "n", "x" }, "<C-8>", function() MultiCursor.actions.search_current() end, { desc = "Cursors: expand search" }) -- <C-*>
map({ "n", "x", "o" }, "<C-n>", function() MultiCursor.actions.match_add(1) end, { desc = "Cursors: add next match" })
map({ "n", "x", "o" }, "<C-p>", function() MultiCursor.actions.match_add(-1) end,
  { desc = "Cursors: add previous match" })
map({ "n", "x", "o" }, "<C-S-n>", function() MultiCursor.actions.match_skip(1) end, { desc = "Cursors: skip next match" })
map({ "n", "x", "o" }, "<C-S-p>", function() MultiCursor.actions.match_skip(-1) end,
  { desc = "Cursors: skip previous match" })
map({ "n", "x" }, "gm", function() MultiCursor.multi_operator({ op1 = "iw", op2 = nil }) end,
  { desc = "Cursors: match word (op)" })
map({ "n", "x" }, "<Leader>|", function() MultiCursor.actions.align() end, { desc = "Cursors: align" })

-- vim.keymap.set({ "n", "x" }, "q", "<Nop>")
-- vim.keymap.set({ "n", "x" }, "+", "q", { remap = false, desc = "Record macro" })
-- vim.keymap.set({ "n", "x" }, "-", "@", { remap = false, desc = "Replay macro" })
-- vim.keymap.set({ "n", "x" }, "g/", "q/", { remap = false, desc = "Cmdline: search" })
-- vim.keymap.set({ "n", "x" }, "g?", "q?", { remap = false, desc = "Cmdline: search backward" })
-- vim.keymap.set({ "n", "x" }, "g:", "q:", { remap = false, desc = "Cmdline: command" })
-- vim.keymap.set({ "n", "x" }, "qq", "Q", { remap = false, desc = "Cursors: place" })
-- vim.keymap.set({ "n", "x" }, "Q", "<Nop>")
-- vim.keymap.set("n", "qf", function() MultiCursor.actions.toggle_follow() end, { desc = "Cursors: toggle follow" })
-- vim.keymap.set({ "n", "x" }, "qu", function() MultiCursor.actions.restore() end, { desc = "Cursors: restore" })
-- -- vim.keymap.set({ "n", "x" }, "gQ", "<Nop>")
-- vim.keymap.set({ "n", "x", "o" }, "ql", function() MultiCursor.actions.jump_next(1) end, { desc = "Cursors: jump next" })
-- vim.keymap.set({ "n", "x", "o" }, "qh", function() MultiCursor.actions.jump_next(-1) end, { desc = "Cursors: jump previous" })
-- vim.keymap.set("n", "qj", function() MultiCursor.actions.line_add(1) end, { desc = "Cursors: add below" })
-- vim.keymap.set("n", "qk", function() MultiCursor.actions.line_add(-1) end, { desc = "Cursors: add above" })
-- vim.keymap.set({ "n", "x" }, "q*", function() MultiCursor.actions.search_current() end, { desc = "Cursors: expand search" })
-- vim.keymap.set({ "n", "x" }, "qn", function() MultiCursor.actions.match_add(1) end, { desc = "Cursors: add next match" })
-- vim.keymap.set({ "n", "x" }, "qp", function() MultiCursor.actions.match_add(-1) end, { desc = "Cursors: add previous match" })
-- vim.keymap.set({ "n", "x" }, "qN", function() MultiCursor.actions.match_skip(1) end, { desc = "Cursors: skip next match" })
-- vim.keymap.set({ "n", "x" }, "qP", function() MultiCursor.actions.match_skip(-1) end, { desc = "Cursors: skip previous match" })
-- vim.keymap.set({ "n", "x" }, "qm", function() MultiCursor.multi_operator() end, { desc = "Cursors: match in range (op)(op)" })
-- vim.keymap.set({ "n", "x" }, "qM", function() MultiCursor.multi_operator({ op1 = nil, op2 = "_" }) end, { desc = "Cursors: match in line (op)" })
-- vim.keymap.set({ "n", "x" }, "qw", function() MultiCursor.multi_operator({ op1 = "iw", op2 = nil }) end, { desc = "Cursors: match word (op)" })
-- vim.keymap.set({ "n", "x" }, "qW", function() MultiCursor.multi_operator({ op1 = "iw", op2 = "_" }) end, { desc = "Cursors: match word in line" })
-- vim.keymap.set("n", { "qa", "q@" }, function() MultiCursor.actions.motion_add() end, { desc = "Cursors: add by motion (op)" })
-- vim.keymap.set({ "n", "x" }, "q]", function() MultiCursor.actions.rotate_operator(1) end, { desc = "Cursors: rotate next (op)" })
-- vim.keymap.set({ "n", "x" }, "q[", function() MultiCursor.actions.rotate_operator(-1) end, { desc = "Cursors: rotate previous (op)" })
-- vim.keymap.set("n", "q]]", function() MultiCursor.actions.rotate_operator(1, { op = "_" }) end, { desc = "Cursors: rotate next line" })
-- vim.keymap.set("n", "q[[", function() MultiCursor.actions.rotate_operator(-1, { op = "_" }) end, { desc = "Cursors: rotate previous line" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
