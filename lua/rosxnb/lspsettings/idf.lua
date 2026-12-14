-- Decides whether a buffer belongs to an ESP-IDF project, so exactly one of
-- clangd / esp_clangd attaches to it.
local M = {}

-- Returns the project root for ESP-IDF buffers, nil for everything else.
function M.root(bufnr)
	-- Your own projects: the folder holding sdkconfig.
	local root = vim.fs.root(bufnr, { "sdkconfig" })
	if root then
		return root
	end
	-- ESP-IDF's own sources (reached by go-to-definition) have no sdkconfig:
	-- reuse the root of the esp_clangd client that is already running.
	local path = vim.api.nvim_buf_get_name(bufnr)
	if path:find("/esp-idf/", 1, true) or path:find("/.espressif/", 1, true) or path:find("/managed_components/", 1, true) then
		local client = vim.lsp.get_clients({ name = "esp_clangd" })[1]
		return client and client.root_dir or nil
	end
	return nil
end

function M.is_idf(bufnr)
	return M.root(bufnr) ~= nil
end

return M
