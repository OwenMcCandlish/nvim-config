return {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-telescope/telescope.nvim",
    },
    config = function()
        local harpoon = require("harpoon")

        harpoon:setup({
            settings = {
                -- Keep menu edits and the on-disk project list in sync.
                save_on_toggle = true,
                sync_on_ui_close = true,
            },
        })

        -- Make the active file easy to spot in the Harpoon menu.
        local extensions = require("harpoon.extensions")
        harpoon:extend(extensions.builtins.highlight_current_file())

        local function open_telescope()
            local file_paths = {}
            for _, item in ipairs(harpoon:list().items) do
                table.insert(file_paths, item.value)
            end

            local telescope_config = require("telescope.config").values
            require("telescope.pickers").new({
                -- Do not replace the picker resumed by <leader>pr.
                cache_picker = false,
            }, {
                prompt_title = "Harpoon",
                finder = require("telescope.finders").new_table({
                    results = file_paths,
                }),
                previewer = telescope_config.file_previewer({}),
                sorter = telescope_config.generic_sorter({}),
            }):find()
        end

        vim.keymap.set("n", "<leader>ha", function()
            harpoon:list():add()
        end, { desc = "Harpoon: add current file" })

        vim.keymap.set("n", "<leader>hh", function()
            harpoon.ui:toggle_quick_menu(harpoon:list())
        end, { desc = "Harpoon: toggle menu" })

        vim.keymap.set("n", "<leader>ht", open_telescope, {
            desc = "Harpoon: open Telescope picker",
        })

        for index = 1, 4 do
            vim.keymap.set("n", "<leader>h" .. index, function()
                harpoon:list():select(index)
            end, { desc = "Harpoon: open file " .. index })
        end

        vim.keymap.set("n", "<leader>hp", function()
            harpoon:list():prev()
        end, { desc = "Harpoon: previous file" })

        vim.keymap.set("n", "<leader>hn", function()
            harpoon:list():next()
        end, { desc = "Harpoon: next file" })
    end,
}
