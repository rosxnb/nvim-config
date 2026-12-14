-- clangd writes its progress tracing to stderr, which Nvim records in lsp.log at
-- ERROR level -- that is what grew the log to 272 MB. Only log real errors.
return {
	cmd = {
		"clangd",
		"--log=error",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=iwyu",
	},
	-- Stay off ESP-IDF projects; esp_clangd.lua handles those.
	root_dir = function(bufnr, on_dir)
		if require("rosxnb.lspsettings.idf").is_idf(bufnr) then
			return
		end
		on_dir(vim.fs.root(bufnr, {
			".clangd", ".clang-tidy", ".clang-format", "compile_commands.json",
			"compile_flags.txt", "configure.ac", ".git",
		}) or vim.fn.getcwd())
	end,
}
