return {
    "craftzdog/mini.diff",
    branch = "feat/grouping",
    lazy = false,
    config = function()
        local diff = require("mini.diff")
        local sign_namespace = vim.api.nvim_create_namespace("MiniDiffOverlaySigns")
        local sign_style = {
            add = { text = "+", highlight = "MiniDiffOverlaySignAdd" },
            change = { text = "~", highlight = "MiniDiffOverlaySignChange" },
            delete = { text = "-", highlight = "MiniDiffOverlaySignDelete" },
        }

        local function set_highlights()
            for _, kind in ipairs({ "Add", "Change", "Delete" }) do
                vim.api.nvim_set_hl(0, "MiniDiffSign" .. kind, { link = "LineNr" })
            end
            vim.api.nvim_set_hl(0, "MiniDiffOverlaySignAdd", { link = "Added" })
            vim.api.nvim_set_hl(0, "MiniDiffOverlaySignChange", { link = "Changed" })
            vim.api.nvim_set_hl(0, "MiniDiffOverlaySignDelete", { link = "Removed" })
        end

        local function update_overlay_signs(buf)
            vim.api.nvim_buf_clear_namespace(buf, sign_namespace, 0, -1)
            local data = diff.get_buf_data(buf)
            if not data or not data.overlay then return end

            local signs_by_row = {}
            for _, hunk in ipairs(data.hunks) do
                local first = math.max(hunk.buf_start, 1)
                local last = first + math.max(hunk.buf_count, 1) - 1
                for line = first, last do
                    signs_by_row[line - 1] = signs_by_row[line - 1] or sign_style[hunk.type]
                end
            end
            for row, sign in pairs(signs_by_row) do
                vim.api.nvim_buf_set_extmark(buf, sign_namespace, row, 0, {
                    sign_text = sign.text,
                    sign_hl_group = sign.highlight,
                    priority = 200,
                })
            end
        end

        diff.setup({
            view = { style = "number", overlay_style = "hunk" },
            mappings = {
                apply = ";h",
                reset = ";H",
                textobject = ";h",
            },
        })
        set_highlights()

        local group = vim.api.nvim_create_augroup("MiniDiffOverlaySigns", { clear = true })
        vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_highlights })
        vim.api.nvim_create_autocmd("User", {
            group = group,
            pattern = "MiniDiffUpdated",
            callback = function(event) update_overlay_signs(event.buf) end,
        })

        vim.keymap.set("n", ";d", function()
            diff.toggle_overlay(0)
            update_overlay_signs(vim.api.nvim_get_current_buf())
        end, { desc = "Toggle diff overlay" })
    end,
}
