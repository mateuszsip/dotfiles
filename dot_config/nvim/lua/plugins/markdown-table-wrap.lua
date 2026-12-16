return {
  {
    "ice345/markdown-table-wrap.nvim",
    ft = "markdown",
    -- TEMP: Neovim 0.13 removed BufModifiedSet (use OptionSet "modified"),
    -- but the plugin still registers it and errors on load. Translate it
    -- until upstream fixes it. OptionSet's args.buf is 0; the changed buffer
    -- is current while the autocmd runs, so pass that instead.
    init = function()
      if vim.fn.exists("##BufModifiedSet") == 1 then
        return
      end
      local create = vim.api.nvim_create_autocmd
      vim.api.nvim_create_autocmd = function(event, opts)
        local events = type(event) == "table" and event or { event }
        if not vim.tbl_contains(events, "BufModifiedSet") or opts.buffer or opts.pattern then
          return create(event, opts)
        end
        local cb = opts.callback
        local id = create("OptionSet", vim.tbl_extend("force", opts, {
          pattern = "modified",
          callback = type(cb) == "function" and function(args)
            args.buf = vim.api.nvim_get_current_buf()
            return cb(args)
          end or nil,
        }))
        local rest = vim.tbl_filter(function(e)
          return e ~= "BufModifiedSet"
        end, events)
        return #rest > 0 and create(rest, opts) or id
      end
    end,
    keys = {
      -- Cell navigation. Also registered for the float's own buffer
      -- (filetype markdown-table-wrap), otherwise the keys would be dead
      -- while the float has focus.
      {
        "<A-j>",
        "<cmd>MarkdownTablePrevCell<cr>",
        desc = "Prev table cell",
        ft = { "markdown", "markdown-table-wrap" },
      },
      {
        "<A-k>",
        "<cmd>MarkdownTableNextRow<cr>",
        desc = "Next table row",
        ft = { "markdown", "markdown-table-wrap" },
      },
      {
        "<A-l>",
        "<cmd>MarkdownTablePrevRow<cr>",
        desc = "Prev table row",
        ft = { "markdown", "markdown-table-wrap" },
      },
      {
        "<A-;>",
        "<cmd>MarkdownTableNextCell<cr>",
        desc = "Next table cell",
        ft = { "markdown", "markdown-table-wrap" },
      },
      {
        "<leader>mf",
        "<cmd>MarkdownTableTogglePreview<cr>",
        desc = "Markdown: Float table",
        ft = { "markdown", "markdown-table-wrap" },
      },
    },
    opts = {
      -- Show the table in a floating window instead of the full-document
      -- Reader, which used to replace the buffer as soon as it contained a
      -- table. A float cannot be the automatic mode: refresh_auto has no
      -- float branch and would fall through to inline rendering, so auto
      -- preview stays off and <leader>mf opens the float on demand
      -- (q/<Esc> closes it and returns to the same logical cell).
      preview_mode = "float",
      auto_preview = false,
      row_separator = true,
      max_col_width = 70,
      inline_viewport_scrolling = false,
      highlight_preset = "default",
      highlights = {
        border = { fg = "#B7B5AC" },
        inline = { link = "Normal" },
        header = { fg = "#403E3C", bold = true },
        code = { fg = "#878580" },
      },
    },
  },
}
