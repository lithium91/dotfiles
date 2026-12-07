return {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
        {
            "<leader>f",
            function()
                require("conform").format({ lsp_format = "fallback" })
            end,
            mode = { "n", "v" },
            desc = "Format",
        },
    },
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
            sh = { "shfmt" },
            bash = { "shfmt" },
        },
        format_on_save = { timeout_ms = 2000, lsp_format = "fallback" },
    },
}
