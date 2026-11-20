return {
  {
    "alexpasmantier/tv.nvim",
    cmd = { "Tv" },
    config = function()
      local tv = require("tv")
      local h = tv.handlers
      tv.setup {
        channels = {
          files = {
            keybinding = "<leader>fv",
            handlers = {
              ["<CR>"] = h.open_as_files,
              ["<C-s>"] = h.open_in_split,
              ["<C-v>"] = h.open_in_vsplit,
              ["<C-y>"] = h.copy_to_clipboard,
            },
          },
          text = {
            keybinding = "<leader>sv",
            handlers = {
              ["<CR>"] = h.open_at_line,
              ["<C-s>"] = h.open_in_split,
              ["<C-v>"] = h.open_in_vsplit,
              ["<C-y>"] = h.copy_to_clipboard,
            },
          },
        },
        tv_binary = "tv",
      }
    end,
  },
}