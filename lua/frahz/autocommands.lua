vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight on yank',
    group = vim.api.nvim_create_augroup('highlight_yank', { clear = true }),
    callback = function()
        vim.hl.hl_op()
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "msg",
    desc = "Match UI2 notifications to the editor background",
    callback = function()
        vim.opt_local.winhighlight:append("NormalFloat:Normal")
    end,
})
