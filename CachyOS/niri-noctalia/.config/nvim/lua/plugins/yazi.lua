return {
  {
    "mikavilpas/yazi.nvim",
    cmd = { "Yazi" },
    keys = {
      { "<leader>y", "<cmd>Yazi<cr>", desc = "Yazi (current file)" },
      { "<leader>yy", "<cmd>Yazi cwd<cr>", desc = "Yazi (cwd)" },
      { "<leader>yY", "<cmd>Yazi toggle<cr>", desc = "Yazi (toggle)" },
    },
    ---@type YaziConfig
    opts = {
      open_for_directories = true,
      keymaps = {
        show_help = "<f1>",
      },
    },
  },
}