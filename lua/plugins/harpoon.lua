-- Pin the handful of files you're working on and jump to each with one key.
return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = function()
    local function list() return require("harpoon"):list() end
    local keys = {
      { "<leader>a", function() list():add() end, desc = "Harpoon: pin file" },
      {
        "<leader>h",
        function() require("harpoon").ui:toggle_quick_menu(list()) end,
        desc = "Harpoon: menu",
      },
    }
    for i = 1, 5 do
      table.insert(keys, {
        "<leader>" .. i,
        function() list():select(i) end,
        desc = "Harpoon: file " .. i,
      })
    end
    return keys
  end,
  config = function()
    require("harpoon"):setup()
  end,
}
