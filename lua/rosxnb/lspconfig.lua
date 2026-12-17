local M = {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        {
            "folke/neodev.nvim",
        },
    },
}

local function lsp_keymaps(bufnr)
    local opts = { noremap = true, silent = true }
    local keymap = vim.api.nvim_buf_set_keymap
    keymap(  bufnr,  "n",  "gD",          "<cmd>lua vim.lsp.buf.declaration()<CR>",                         opts  )
    keymap(  bufnr,  "n",  "gd",          "<cmd>lua vim.lsp.buf.definition()<CR>",                          opts  )
    keymap(  bufnr,  "n",  "K",           "<cmd>lua vim.lsp.buf.hover()<CR>",                               opts  )
    keymap(  bufnr,  "n",  "gI",          "<cmd>lua vim.lsp.buf.implementation()<CR>",                      opts  )
    keymap(  bufnr,  "n",  "gr",          "<cmd>lua vim.lsp.buf.references()<CR>",                          opts  )
    keymap(  bufnr,  "n",  "gl",          "<cmd>lua vim.diagnostic.open_float()<CR>",                       opts  )
	keymap(  bufnr,  "n",  "<leader>lf",  "<cmd>lua vim.lsp.buf.format{ async = true }<cr>",                opts  )
	keymap(  bufnr,  "n",  "<leader>li",  "<cmd>LspInfo<cr>",                                               opts  )
	keymap(  bufnr,  "n",  "<leader>lI",  "<cmd>Mason<cr>",                                                 opts  )
	keymap(  bufnr,  "n",  "<leader>la",  "<cmd>lua vim.lsp.buf.code_action()<cr>",                         opts  )
	keymap(  bufnr,  "n",  "<leader>lj",  "<cmd>lua vim.diagnostic.jump({count=1, float=true})<cr>",        opts  )
	keymap(  bufnr,  "n",  "<leader>lk",  "<cmd>lua vim.diagnostic.jump({count=-1, float=true})<cr>",       opts  )
	keymap(  bufnr,  "n",  "<leader>lr",  "<cmd>lua vim.lsp.buf.rename()<cr>",                              opts  )
	keymap(  bufnr,  "n",  "<leader>ls",  "<cmd>lua vim.lsp.buf.signature_help()<CR>",                      opts  )
	keymap(  bufnr,  "n",  "<leader>lq",  "<cmd>lua vim.diagnostic.setloclist()<CR>",                       opts  )
	keymap(  bufnr,  "n",  "<leader>lh",  "<cmd>lua require('rosxnb.lspconfig').toggle_inlay_hints()<cr>",  opts  )
end

M.on_attach = function(_, bufnr)
    lsp_keymaps(bufnr)

    -- if client.supports_method "textDocument/inlayHint" then
    vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
    -- end
end

function M.common_capabilities()
    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities.textDocument.completion.completionItem.snippetSupport = true
    return capabilities
end

M.toggle_inlay_hints = function()
    local bufnr = vim.api.nvim_get_current_buf()
    local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
    vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
end

function M.config()
    local icons = require "rosxnb.icons"

    local servers = {
        "html",
        "cssls",
        "bashls",
        "jsonls",
        "lua_ls",
        "clangd",
        "esp_clangd",
        "eslint",
        "yamlls",
        "pyright",
        "ts_ls",
        "omnisharp",
        "metal_ls",
        "marksman",
        "texlab",
    }

    local default_diagnostic_config = {
        signs = {
            text = {
                [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
                [vim.diagnostic.severity.WARN]  = icons.diagnostics.Warning,
                [vim.diagnostic.severity.HINT]  = icons.diagnostics.Hint,
                [vim.diagnostic.severity.INFO]  = icons.diagnostics.Information,
            },
            -- Optional: if you want number column highlighting too:
            -- numhl = {
                --   [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
                --   [vim.diagnostic.severity.WARN]  = "DiagnosticSignWarn",
                --   [vim.diagnostic.severity.HINT]  = "DiagnosticSignHint",
                --   [vim.diagnostic.severity.INFO]  = "DiagnosticSignInfo",
                -- },
        },
        virtual_text = false,
        update_in_insert = false,
        underline = true,
        severity_sort = true,
        float = {
            focusable = true,
            style = "minimal",
            border = "rounded",
            source = true,
            header = "",
            prefix = "",
        },
    }

    vim.diagnostic.config(default_diagnostic_config)

    -- vim.lsp.with() was removed in Nvim 0.12; 'winborder' is the replacement and
    -- covers hover, signature help and every other float that doesn't set its own.
    vim.o.winborder = "rounded"

    -- pyright (1.1.405) tags rename edits with annotationId="default" but omits the
    -- WorkspaceEdit.changeAnnotations map the spec requires; Nvim 0.12 asserts on that
    -- ("change_annotations must be provided for annotated text edits"). Pyright ignores
    -- the changeAnnotationSupport capability, so strip dangling annotationIds here.
    local util = vim.lsp.util
    local apply_workspace_edit = util.apply_workspace_edit
    util.apply_workspace_edit = function(workspace_edit, ...)
        if workspace_edit and workspace_edit.changeAnnotations == nil then
            local function strip(edits)
                for _, e in ipairs(edits or {}) do
                    e.annotationId = nil
                end
            end
            for _, change in ipairs(workspace_edit.documentChanges or {}) do
                if change.edits then
                    strip(change.edits)
                end
            end
            for _, edits in pairs(workspace_edit.changes or {}) do
                strip(edits)
            end
        end
        return apply_workspace_edit(workspace_edit, ...)
    end

    for _, server in pairs(servers) do
        local opts = {
            on_attach = M.on_attach,
            capabilities = M.common_capabilities(),
        }

        local require_ok, settings = pcall(require, "rosxnb.lspsettings." .. server)
        if require_ok then
            opts = vim.tbl_deep_extend("force", settings, opts)
        end

        if server == "lua_ls" then
            require("neodev").setup {}
        end

        vim.lsp.config(server, opts)
    end

    vim.lsp.enable(servers)
end

return M
