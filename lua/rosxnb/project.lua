-- Projects. The working directory follows the project of the file you're in
-- (nearest folder with .git, pyproject.toml, ...), and every project you work
-- in is remembered. <leader>fp (telescope.lua) lists them; choosing one changes
-- the working directory and opens a file finder in it. nvim-tree follows:
-- sync_root_with_cwd catches the picker's change, and update_focused_file's
-- update_root the changes made on entering a buffer (those come from an
-- autocommand, so they fire no DirChanged).
--
-- This is the maintained fork: ahmedkhalf/project.nvim calls
-- vim.lsp.buf_get_clients(), which Neovim 0.12 removed.
return {
    "DrKJeff16/project.nvim",
    -- Not lazy: projects are detected as buffers are entered.
    lazy = false,
    dependencies = { "nvim-telescope/telescope.nvim" },
    opts = {
        -- Find the root from .git and the other markers only. With LSP roots on,
        -- none-ls (one client for every buffer, rooted where it first started)
        -- would move the working directory into the wrong project.
        lsp = { enabled = false },
    },
}
