local M = {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = "Gitsigns",
}

M.config = function()
    local icons = require "rosxnb.icons"

    local signs = {
        add          = { text = icons.ui.BoldLineMiddle },
        change       = { text = icons.ui.BoldLineDashedMiddle },
        delete       = { text = icons.ui.TriangleShortArrowRight },
        topdelete    = { text = icons.ui.TriangleShortArrowRight },
        changedelete = { text = icons.ui.BoldLineMiddle },
    }

    require("gitsigns").setup {
        signs = signs,
        signs_staged = signs,
        watch_gitdir = {
            follow_files = true,
        },
        attach_to_untracked = true,
        current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
        update_debounce = 200,
        max_file_length = 40000,
        preview_config = {
            border = "rounded",
            style = "minimal",
            relative = "cursor",
            row = 0,
            col = 1,
        },
        on_attach = function(buffer)
            local gs = require "gitsigns"

            local function map(mode, l, r, desc)
                vim.keymap.set(mode, l, r, { buffer = buffer, desc = desc })
            end

            map(  "n",           "]h",           function() gs.nav_hunk("next") end,            "Next Hunk"             )
            map(  "n",           "[h",           function() gs.nav_hunk("prev") end,            "Prev Hunk"             )
            map(  "n",           "<leader>ghp",  gs.preview_hunk,                               "Preview Hunk"          )
            map(  "n",           "<leader>ghb",  function() gs.blame_line({ full = true }) end, "Blame Line"            )
            map(  "n",           "<leader>ghd",  gs.diffthis,                                   "Diff This"             )
            map(  "n",           "<leader>ghD",  function() gs.diffthis("~") end,               "Diff This ~"           )
        end,
    }
end

return M
