return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
    "MunifTanjim/nui.nvim",
  },
  lazy = false, -- neo-tree will lazily load itself
  config = function()
    require("neo-tree").setup({
      commands = {
        copy_abs_path = function(state)
          local node = state.tree:get_node()
          if node.type ~= "message" then
            vim.fn.setreg("+", node.path)
            vim.notify("Copied: " .. node.path)
          end
        end,
      },
      filesystem = {
        window = {
          mappings = {
            ["Y"] = "copy_abs_path",
          },
        },
      },
    })
    vim.keymap.set('n', '<C-n>', ':Neotree filesystem<CR>', {})
  end
}
