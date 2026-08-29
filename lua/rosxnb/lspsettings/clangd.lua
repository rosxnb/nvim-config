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
}
