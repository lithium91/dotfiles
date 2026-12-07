return {
    "zenbones-theme/zenbones.nvim",
    dependencies = "rktjmp/lush.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        vim.o.background = "light"
        vim.g.seoulbones_lightness = "bright"
        vim.cmd.colorscheme("seoulbones")
    end,
}
