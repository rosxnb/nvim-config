-- Espressif's clangd for ESP-IDF projects (Xtensa/RISC-V targets).
-- Mason's and Apple's clangd can't parse ESP32 code. This one is installed by
-- ESP-IDF's install.sh; flag fixes live in ~/CodeHub/Learning/WiFi/esp/.clangd.
-- Version folders change when ESP-IDF updates:
--   ls ~/.espressif/tools/esp-clangd ~/.espressif/tools/xtensa-esp-elf
local idf = require "rosxnb.lspsettings.idf"

return {
	cmd = {
		vim.fn.expand "~/.espressif/tools/esp-clangd/esp-21.1.3_20260408/esp-clangd/bin/clangd",
		"--log=error",
		"--background-index",
		"--header-insertion=iwyu",
		-- lets clangd ask ESP-IDF's GCC where its system headers are
		-- (build the path by hand: vim.fn.expand would expand the ** glob itself)
		"--query-driver=" .. vim.env.HOME .. "/.espressif/tools/**/bin/*-elf-gcc",
	},
	filetypes = { "c", "cpp" },
	root_dir = function(bufnr, on_dir)
		local root = idf.root(bufnr)
		if root then
			on_dir(root)
		end
	end,
}
