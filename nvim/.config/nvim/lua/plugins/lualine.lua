return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        options = {
            globalstatus = true,
            section_separators = "",
            component_separators = { left = "", right = "|" },
        },
        sections = {
            lualine_a = {
                {
                    "mode",
                    fmt = function(m)
                        return m:sub(1, 1)
                    end,
                },
            },
            lualine_b = {},
            lualine_c = {
                { "filename", symbols = { modified = "~", readonly = "" } },
                "diagnostics",
            },
            lualine_x = { { "filetype", icons_enabled = false } },
            lualine_y = { { "branch", icon = "" } },
            lualine_z = { "location", "progress" },
        },
    },
}
