return {
  "obsidian-nvim/obsidian.nvim",
  version = "*", -- recommended, use latest release instead of latest commit
  -- Must load before the note buffer's FileType fires: obsidian registers its
  -- buffer-local BufEnter hook (which runs the enter_note callback below) from
  -- a FileType=markdown autocmd. Lazy-loading on `keys` alone means that hook
  -- is never registered, so none of the enter_note mappings exist.
  ft = "markdown",
  keys = {
    -- Daily notes (global, work from any buffer)
    { "<leader>odt", "<cmd>Obsidian today<CR>", desc = "Obsidian: Today's note" },
    { "<leader>odr", "<cmd>Obsidian yesterday<CR>", desc = "Obsidian: Yesterday's note" },
    { "<leader>ody", "<cmd>Obsidian tomorrow<CR>", desc = "Obsidian: Tomorrow's note" },
    { "<leader>odd", "<cmd>Obsidian dailies -3 2<CR>", desc = "Obsidian: Browse daily notes" },
    -- New note at subpath
    {
      "<leader>oN",
      function()
        vim.ui.input({ prompt = "New note (path/name): " }, function(input)
          if input and input ~= "" then
            vim.cmd("Obsidian new " .. input)
          end
        end)
      end,
      desc = "Obsidian: New note",
    },
    -- Quick access
    { "<leader>ot", "<cmd>Obsidian tags<CR>", desc = "Obsidian: Tags" },
    { "<leader>os", "<cmd>Obsidian search<CR>", desc = "Obsidian: Search" },
    { "<leader>oq", "<cmd>Obsidian quick_switch<CR>", desc = "Obsidian: Quick switch" },
    { "<leader>oww", "<cmd>Obsidian workspace work<CR>", desc = "Obsidian: Work workspace" },
    { "<leader>owp", "<cmd>Obsidian workspace personal<CR>", desc = "Obsidian: Personal workspace" },
    { "<leader>owW", "<cmd>Obsidian workspace<CR>", desc = "Obsidian: Pick workspace" },
    {
      "<leader>oT",
      function()
        local ws = Obsidian.workspace
        if not ws then
          vim.notify("No active Obsidian workspace", vim.log.levels.WARN)
          return
        end
        local path = tostring(ws.path) .. "/_todo.md"

        -- :e through the API cannot raise the interactive swap-file
        -- dialog: E325 arrives as a hard Lua error with a traceback.
        -- Catch it and offer the dialog's choices instead.
        local ok, err = pcall(vim.cmd, "edit " .. path)
        if ok then
          return
        end
        if not tostring(err):find("E325", 1, true) then
          error(err) -- not a swap conflict: keep the hard-fail behavior
        end

        -- &directory ends in "//", so swap names are the full path
        -- with "/" encoded as "%" and a literal "%" doubled.
        local function swap_files()
          local dir = vim.o.directory
          if dir:sub(-2) ~= "//" then
            return {}
          end
          local encoded = (path:gsub("%%", "%%%%"):gsub("/", "%%"))
          return vim.fn.glob(vim.fn.expand(dir) .. encoded .. ".sw?", false, true)
        end

        -- shortmess+=A skips the ATTENTION message, which makes the
        -- edit proceed instead of failing through the API again.
        local function edit_without_prompt(cmd)
          local saved = vim.o.shortmess
          vim.cmd("set shortmess+=A")
          pcall(vim.cmd, cmd .. " " .. path)
          vim.cmd("set shortmess=" .. saved)
        end

        vim.ui.select({
          "Delete swap file(s) and edit",
          "Edit anyway",
          "Open read-only",
          "Quit",
        }, {
          prompt = "Swap file exists for " .. path .. ":",
        }, function(_, idx)
          if idx == 1 then
            for _, swp in ipairs(swap_files()) do
              vim.fn.delete(swp)
            end
            edit_without_prompt("edit")
          elseif idx == 2 then
            edit_without_prompt("edit")
          elseif idx == 3 then
            edit_without_prompt("view")
          end
        end)
      end,
      desc = "Obsidian: Todo",
    },
  },
  config = function(_, opts)
    require("obsidian").setup(opts)

    local function update_workspace()
      local cwd = vim.fn.getcwd()
      local work_path = vim.fn.expand("~/dev/work")
      if vim.startswith(cwd, work_path) then
        vim.cmd("Obsidian workspace work")
      else
        vim.cmd("Obsidian workspace personal")
      end
    end

    update_workspace()

    vim.api.nvim_create_autocmd("DirChanged", {
      callback = update_workspace,
    })
  end,
  opts = {
    legacy_commands = false,
    workspaces = {
      {
        name = "personal",
        path = "~/.notes/personal",
        strict = true,
      },
      {
        name = "work",
        path = "~/.notes/work",
        strict = true,
      },
    },

    daily_notes = {
      folder = "_daily",
    },

    link = {
      auto_update = true,
    },

    note_id_func = function(title)
      return require("obsidian.builtin").title_id(title)
    end,

    callbacks = {
      -- Buffer-local mappings, only active inside Obsidian notes
      enter_note = function()
        -- Toggle checkbox (cycles through states: [ ] -> [x] -> etc.)
        -- Note: <CR> (smart_action) already toggles when cursor is ON a checkbox.
        -- This mapping works from anywhere on the line.
        vim.keymap.set("n", "<leader>mCc", "<cmd>Obsidian toggle_checkbox<CR>", {
          buffer = true,
          desc = "Obsidian: Toggle checkbox",
        })
        -- Set specific checkbox state directly
        local actions = require("obsidian.actions")
        vim.keymap.set("n", "<leader>mC<space>", function()
          actions.set_checkbox(" ")
        end, {
          buffer = true,
          desc = "Obsidian: Checkbox unchecked [ ]",
        })
        vim.keymap.set("n", "<leader>mCx", function()
          actions.set_checkbox("x")
        end, {
          buffer = true,
          desc = "Obsidian: Checkbox done [x]",
        })
        vim.keymap.set("n", "<leader>mC~", function()
          actions.set_checkbox("~")
        end, {
          buffer = true,
          desc = "Obsidian: Checkbox in progress [~]",
        })
        vim.keymap.set("n", "<leader>mC!", function()
          actions.set_checkbox("!")
        end, {
          buffer = true,
          desc = "Obsidian: Checkbox important [!]",
        })
        vim.keymap.set("n", "<leader>mC>", function()
          actions.set_checkbox(">")
        end, {
          buffer = true,
          desc = "Obsidian: Checkbox forwarded [>]",
        })
        vim.keymap.set("n", "<leader>on", "<cmd>Obsidian toc<CR>", {
          buffer = true,
          desc = "Obsidian: Table of contents",
        })
        vim.keymap.set("n", "<leader>ob", "<cmd>Obsidian backlinks<CR>", {
          buffer = true,
          desc = "Obsidian: Backlinks",
        })
        vim.keymap.set("n", "<leader>ol", "<cmd>Obsidian links<CR>", {
          buffer = true,
          desc = "Obsidian: Links",
        })
        vim.keymap.set("v", "<leader>ol", "<cmd>Obsidian link<CR>", {
          buffer = true,
          desc = "Obsidian: Link selection to existing note",
        })
        vim.keymap.set("v", "<leader>oL", "<cmd>Obsidian link_new<CR>", {
          buffer = true,
          desc = "Obsidian: Link new note from selection",
        })
      end,
    },

    -- obsidian.nvim checks nvim_list_runtime_paths() to detect render-markdown,
    -- but there's a timing race on ft=markdown: obsidian may initialize before
    -- lazy.nvim has added render-markdown to the runtimepath, causing it to
    -- incorrectly enable its own UI (bullets, link icons) on top of render-markdown.
    -- Disable explicitly so render-markdown has sole responsibility for rendering.
    ui = { enable = false },
  },
}
