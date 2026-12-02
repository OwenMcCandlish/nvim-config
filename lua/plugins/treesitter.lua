local parsers = {
    "python",
    "cpp",
    "c",
    "make",
    "lua",
    "vim",
    "vimdoc",
    "query",
    "comment",
    "markdown",
    "markdown_inline",
}

return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local treesitter = require("nvim-treesitter")

            treesitter.setup({})
            treesitter.install(parsers)

            vim.opt.fillchars:append({
                foldopen = "▼",
                foldclose = "▶",
                foldsep = "│",
                foldinner = "│",
            })

            -- Start highlighting and folding for filetypes with an installed parser.
            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    if pcall(vim.treesitter.start, args.buf) then
                        vim.opt_local.foldmethod = "expr"
                        vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
                        vim.opt_local.foldlevel = 99
                        vim.opt_local.foldtext = ""
                        vim.opt_local.foldcolumn = "auto:1"
                    end
                end,
            })
        end,
    },
}
