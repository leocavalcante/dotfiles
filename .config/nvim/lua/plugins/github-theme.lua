return {
    'projekt0n/github-nvim-theme',
    commit = 'c106c9472154d6b2c74b74565616b877ae8ed31d',
    lazy = false,
    priority = 1000,
    config = function()
        local terminal_bg = '#24292e' -- Alacritty's GitHub Dark background.
        require('github-theme').setup({
            groups = {
                github_dark = {
                    Normal = { fg = 'fg1', bg = terminal_bg },
                    NormalNC = { fg = 'fg1', bg = terminal_bg },
                    NormalSB = { fg = 'fg1', bg = terminal_bg },
                    EndOfBuffer = { fg = terminal_bg },
                    NeoTreeEndOfBuffer = { fg = terminal_bg },
                },
            },
        })
        vim.o.background = 'dark'
        vim.cmd.colorscheme('github_dark')
    end,
}
