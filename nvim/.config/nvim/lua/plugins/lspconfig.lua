-- Builtin maps: K hover, grn rename, gra code action, gO symbols, [d ]d diagnostics
local servers = { "lua_ls", "pyright", "ruff", "bashls" }
local tools = { "stylua", "shfmt", "shellcheck" }

return {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        { "mason-org/mason.nvim", opts = {} },
        "mason-org/mason-lspconfig.nvim",
    },
    config = function()
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
                },
            },
        })

        -- Let pyright handle hover
        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
                local client = vim.lsp.get_client_by_id(args.data.client_id)
                if client and client.name == "ruff" then
                    client.server_capabilities.hoverProvider = false
                end

                local fzf = function(cmd)
                    return function()
                        require("fzf-lua")[cmd]()
                    end
                end
                local map = function(lhs, rhs, desc)
                    vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
                end
                map("gd", fzf("lsp_definitions"), "Go to definition")
                map("gD", vim.lsp.buf.declaration, "Go to declaration")
                map("grr", fzf("lsp_references"), "References")
                map("gri", fzf("lsp_implementations"), "Implementations")
                map("grt", fzf("lsp_typedefs"), "Type definition")
            end,
        })

        require("mason-lspconfig").setup({ ensure_installed = servers })

        local registry = require("mason-registry")
        registry.refresh(function()
            for _, name in ipairs(tools) do
                local ok, pkg = pcall(registry.get_package, name)
                if ok and not pkg:is_installed() then
                    pkg:install()
                end
            end
        end)
    end,
}
