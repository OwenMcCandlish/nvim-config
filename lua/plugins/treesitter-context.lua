return {
    "nvim-treesitter/nvim-treesitter-context",
    opts = {
        enable = false,
        multiwindow = true,
    },
    keys = {
        { "<leader>tc", "<cmd>TSContext toggle<CR>", desc = "Toggle Context" },
    },
}

