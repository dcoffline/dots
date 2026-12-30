return {
  -- Interactive motion drills inside Neovim (:VimBeGood)
  {
    "ThePrimeagen/vim-be-good",
    cmd = "VimBeGood",
  },

  -- Live habit coach (toggle on/off with <leader>uH or :Hardtime toggle)
  {
    "m4xshen/hardtime.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    cmd = "Hardtime",
    keys = {
      { "<leader>uH", "<cmd>Hardtime toggle<cr>", desc = "Toggle Hardtime Coach" },
    },
    opts = {
      enabled = false,
      disable_mouse = false,
    },
  },
}
