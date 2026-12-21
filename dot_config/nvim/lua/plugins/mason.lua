-- Tools / formatters / linters only.
-- LSP servers are installed via nvim-lspconfig `opts.servers` (see lsp.lua):
-- LazyVim auto-installs + enables any enabled server whose mason package
-- exists. Keeping LSP servers out of this list avoids two concurrent
-- `p:install()` loops racing on the same package and throwing
-- "Package is already installing." at startup.
--
-- The same throw happens inside one loop when a tool is listed twice
-- (lang extras + this file) and isn't installed yet: LazyVim calls
-- `p:install()` per entry with no dedupe. So the merged list is deduped below.
--
-- copilot-language-server is NOT here: LazyVim's ai.sidekick extra enables
-- the lspconfig `copilot` server, so mason-lspconfig already installs it.
return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      local tools = vim.list_extend(opts.ensure_installed or {}, {
        "cmakelang",
        "cmakelint",
        "hadolint",
        "markdown-toc",
        "markdownlint",
        "php-cs-fixer",
        "phpcs",
        "phpstan",
        "shellcheck",
        "shfmt",
        "sqlfluff",
        "stylua",
        "twig-cs-fixer",
        "twigcs",
      })
      local seen = {}
      opts.ensure_installed = vim.tbl_filter(function(tool)
        if seen[tool] then
          return false
        end
        seen[tool] = true
        return true
      end, tools)
    end,
  },
}
