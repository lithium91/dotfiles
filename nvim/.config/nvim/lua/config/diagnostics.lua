vim.diagnostic.config({
    signs = false,
    underline = true,
    severity_sort = true,
    virtual_text = { spacing = 2, source = "if_many", prefix = "" },
    float = { source = true },
})

-- Keep virtual text background transparent across colorschemes
local function clear_virtual_text_bg()
    for _, sev in ipairs({ "Error", "Warn", "Info", "Hint" }) do
        local group = "DiagnosticVirtualText" .. sev
        local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
        hl.bg = nil
        vim.api.nvim_set_hl(0, group, hl)
    end
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = clear_virtual_text_bg })
clear_virtual_text_bg()
