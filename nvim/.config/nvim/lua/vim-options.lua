vim.cmd("set expandtab")
vim.cmd("set tabstop=4")
vim.cmd("set softtabstop=4")
vim.cmd("set shiftwidth=4")
vim.cmd("set number relativenumber")

vim.keymap.set('n', '<leader>cf', ':let @+=expand("%:p")<CR>', { desc = 'Copy file path' })
