return {
    'sainnhe/gruvbox-material',
    commit = '831b471aa32642bbe0ee746bb972759176ef9383',
    lazy = false,
    priority = 1000,
    init = function()
        vim.g.gruvbox_material_background = 'hard'
        vim.g.gruvbox_material_foreground = 'material'
        vim.g.gruvbox_material_better_performance = 1
    end,
    config = function()
        vim.o.background = 'dark'
        vim.cmd.colorscheme('gruvbox-material')
    end,
}
