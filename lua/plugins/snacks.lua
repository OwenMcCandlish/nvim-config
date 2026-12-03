local function open_lazygit()
    Snacks.lazygit({
        env = {
            NVIM = vim.v.servername,
            LG_NVIM_SOURCE_WIN = tostring(vim.api.nvim_get_current_win()),
        },
    })
end

return {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    opts = {
        lazygit = {
            enable = true,
            theme = {
                activeBorderColor = { fg = "WarningMsg", bold = true },
            },
        },
        win = {
            keys = {
                ["<c-h>"] = { function() vim.fn.system('tmux if -F "#{pane_at_left}"   "" "select-pane -L"') end, mode = "t", desc = "Navigate left" },
                ["<c-j>"] = { function() vim.fn.system('tmux if -F "#{pane_at_bottom}" "" "select-pane -D"') end, mode = "t", desc = "Navigate down" },
                ["<c-k>"] = { function() vim.fn.system('tmux if -F "#{pane_at_top}"    "" "select-pane -U"') end, mode = "t", desc = "Navigate up" },
                ["<c-l>"] = { function() vim.fn.system('tmux if -F "#{pane_at_right}"  "" "select-pane -R"') end, mode = "t", desc = "Navigate right" },
            },
        },
        scroll = {
            enable = true,
            animate = { duration = { step = 10, total = 150 } },
        },
        git = {
            enable = true,
        },
    },
    keys = {
        { ";g", open_lazygit, desc = "Lazygit" },
        { ";b", function() Snacks.git.blame_line() end, desc = "Git Blame Line" },
    }
}
