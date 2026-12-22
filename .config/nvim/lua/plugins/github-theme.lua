return {
    'projekt0n/github-nvim-theme',
    commit = 'c106c9472154d6b2c74b74565616b877ae8ed31d',
    lazy = false,
    priority = 1000,
    config = function()
        require('github-theme').setup()
        vim.o.background = 'dark'
        vim.cmd.colorscheme('github_dark')
    end,
}
