return {
    'echasnovski/mini.files',
    version = false,
    opts = {
        -- mappings = {
        --     close = "<Esc>"
        -- }
    },
    config = function()
        local MiniFiles = require("mini.files")

        -- Open mini.files focused on the current file (or cwd if the
        -- buffer has no file name, e.g. a scratch buffer).
        local function open_at_current_file()
            local path = vim.api.nvim_buf_get_name(0)
            if path == "" or vim.fn.filereadable(path) == 0 then
                path = nil -- fall back to the current working directory
            end
            -- second arg `false` => don't reuse the last-opened explorer state,
            -- so it always re-anchors on the current file.
            MiniFiles.open(path, false)
        end

        local function open_at_project_root()
            MiniFiles.open(vim.fn.getcwd(), false)
        end

        -- Toggle the editor
        vim.keymap.set("n", "<leader>e",
            function()
                if not MiniFiles.close() then open_at_current_file() end
            end,
            { desc = "Toggle file explorer" }
        )

        vim.keymap.set("n", "<leader>E",
            function()
                if not MiniFiles.close() then open_at_project_root() end
            end,
            { desc = "Toggle file explorer at project root" }
        )

        -- Esc to close
        vim.keymap.set("n", "<Esc>", MiniFiles.close, { desc = "Close file explorer" })
    end
}

