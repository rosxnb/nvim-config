-- Not in Mason/lspconfig; runs from the clone at ~/CodeHub/Projects/metal-ls.
-- initialization_options: compiler (list), extraArgs (list), debounceMs (number).
return {
	cmd = { vim.fn.expand "~/CodeHub/Projects/metal-ls/metal-ls" },
	filetypes = { "metal" },
	root_markers = { ".git" },
}
