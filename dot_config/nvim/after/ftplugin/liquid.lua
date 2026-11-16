-- Prettier format current liquid buffer
-- vim.keymap.set('n', '<leader>ll', ':%!npx prettier --stdin-filepath %<cr>', { desc = 'Shopify Prettier current buffer. Needs prettier and Shopify prettier installed first.', silent = false})
vim.keymap.set('n', '<leader>ll', function() require('conform').format({ async = true }) end, { buffer = true, desc = 'Shopify Prettier current buffer (prettierd, via conform). Needs the project\'s prettier + Shopify liquid plugin.' })
