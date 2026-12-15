-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.relativenumber = true
vim.g.trouble_lualine = false -- managed manually in lualine.lua with a cleaner format
vim.g.lazyvim_php_lsp = "phpantom_lsp"

-- 'shell' defaults to $SHELL; a stale value (e.g. the retired /usr/bin/nu
-- in sessions predating the chsh) makes :terminal fail to spawn — fall
-- back to zsh instead of erroring.
if vim.fn.executable(vim.o.shell) == 0 then
  vim.opt.shell = "zsh"
end

-- Rex panes (rexia): no clipboard tool exists there — the rex server strips
-- WAYLAND_DISPLAY, so wl-copy never runs — and LazyVim's clipboard=unnamedplus
-- stops nvim from auto-picking the OSC 52 provider (nvim skips auto OSC 52
-- whenever 'clipboard' is set). Force the provider, so yanks still reach the
-- system clipboard through the terminal, as they do in ghostty via wl-copy.
-- rexia also answers OSC 52 read queries, so `p` pastes from the system
-- clipboard the same way wl-paste does in ghostty.
local has_osc52, osc52 = pcall(require, "vim.ui.clipboard.osc52")
if vim.env.TERM == "xterm-rex" and has_osc52 then
  vim.g.clipboard = {
    name = "OSC 52 (rex pane)",
    copy = {
      ["+"] = osc52.copy("+"),
      ["*"] = osc52.copy("*"),
    },
    paste = {
      ["+"] = osc52.paste("+"),
      ["*"] = osc52.paste("*"),
    },
  }
end
