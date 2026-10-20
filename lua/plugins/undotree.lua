-- Visual undo history: browse and restore any earlier state of the file.
return {
  "mbbill/undotree",
  cmd = "UndotreeToggle",
  keys = {
    { "<leader>u", "<cmd>UndotreeToggle<cr>", desc = "Undo tree" },
  },
}
