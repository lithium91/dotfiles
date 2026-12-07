local function fzf(cmd)
    return function()
        require("fzf-lua")[cmd]()
    end
end

return {
    "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = "FzfLua",
    keys = {
        { "<leader><space>", fzf("files"), desc = "Files" },
        { "<leader>/", fzf("live_grep"), desc = "Grep" },
        { "<leader>b", fzf("buffers"), desc = "Buffers" },
        { "<leader>r", fzf("oldfiles"), desc = "Recent files" },
        { "<leader>s", fzf("lsp_document_symbols"), desc = "Symbols" },
        { "<leader>d", fzf("diagnostics_document"), desc = "Diagnostics" },
        { "<leader>g", fzf("git_status"), desc = "Git status" },
    },
    opts = {
        winopts = {
            height = 1.0,
            width = 1.0,
            preview = { layout = "horizontal" },
        },
    },
}
