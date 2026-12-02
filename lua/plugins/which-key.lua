local mark_hints = { { "m", group = "Marks" } }
for i = 0, 9 do
    mark_hints[#mark_hints + 1] = { "m" .. i, hidden = true }
end

return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = mark_hints,
      triggers = {
          {"<leader>", mode = "n"},
          {"g", mode = "n"},
          {"z", mode = "n"},
          {"m", mode = "n"},
      }
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    },
}
