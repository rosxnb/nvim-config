-- Markdown: rendered in the buffer itself (render-markdown) and, on demand,
-- previewed live in the browser (live-preview). The LSP (marksman) is in
-- lspconfig.lua; prettier (none_ls.lua) already formats markdown.

-- Browser preview on/off. Markdown updates as you type, no save needed.
local function toggle_browser_preview()
    local lp = require "livepreview"
    if lp.is_running() then
        vim.cmd "LivePreview close"
        return
    end
    -- Serve from Neovim's cwd so `../` links and images resolve; a file outside
    -- the cwd would get a broken `../` URL, so serve from its own folder then.
    local file = vim.api.nvim_buf_get_name(0)
    local cwd = vim.fs.normalize(vim.uv.cwd() or "")
    require("livepreview.config").set {
        dynamic_root = not vim.startswith(vim.fs.normalize(file), cwd .. "/"),
    }
    vim.cmd "LivePreview start"
end

return {
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown" },
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        keys = {
            { "<leader>pr", "<cmd>RenderMarkdown buf_toggle<cr>", ft = "markdown", desc = "Toggle in-buffer render" },
        },
        opts = {
            -- Math needs the treesitter latex parser plus a converter
            -- (utftex/latex2text); neither is installed, and the browser
            -- preview renders math with KaTeX anyway.
            latex = { enabled = false },
        },
    },
    {
        "brianhuster/live-preview.nvim",
        cmd = "LivePreview",
        keys = {
            { "<leader>pp", toggle_browser_preview, ft = "markdown", desc = "Toggle browser preview" },
        },
        config = function()
            require("livepreview.config").set {
                port = 5500,
                sync_scroll = true,
            }
        end,
    },
}
