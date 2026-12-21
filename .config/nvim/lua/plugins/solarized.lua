return {
    'tinted-theming/tinted-nvim',
    commit = 'ee28e6f09e402839c129c9eea160472eab93c8f9',
    lazy = false,
    priority = 1000,
    opts = {
        default_scheme = 'base16-solarized-dark',
        schemes = {
            ['base16-solarized-dark'] = {
                ui = function(palette)
                    -- Use classic base0, not the Base16 scheme's brighter base1.
                    palette.ui.global.foreground.normal = palette.base04
                    return palette.ui
                end,
            },
        },
    },
}
