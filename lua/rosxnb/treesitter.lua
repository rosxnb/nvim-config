-- nvim-treesitter (master) registers its query predicates/directives with
-- `{ all = false }`, a compat shim Neovim dropped in 0.12. Handlers now always
-- receive `match` as `table<integer, TSNode[]>`, so `match[id]` is a list, not a
-- node -- which blows up as "attempt to call method 'range' (a nil value)"
-- (e.g. opening any markdown file with a fenced code block).
-- Re-register the affected handlers with the 0.12 signature; behaviour is
-- otherwise identical to nvim-treesitter/lua/nvim-treesitter/query_predicates.lua.
local function patch_query_handlers()
    require "nvim-treesitter.query_predicates" -- must load before we override

    local query = require "vim.treesitter.query"
    local force = { force = true }

    -- 0.12 hands us a node list; older versions handed us a bare node.
    local function first_node(v)
        if type(v) == "table" then
            return v[1]
        end
        return v
    end

    local html_script_type_languages = {
        ["importmap"] = "json",
        ["module"] = "javascript",
        ["application/ecmascript"] = "javascript",
        ["text/ecmascript"] = "javascript",
    }

    local non_filetype_match_injection_language_aliases = {
        ex = "elixir",
        pl = "perl",
        sh = "bash",
        uxn = "uxntal",
        ts = "typescript",
    }

    query.add_predicate("nth?", function(match, _, _, pred)
        local node = first_node(match[pred[2]])
        local n = tonumber(pred[3])
        if node and n and node:parent() and node:parent():named_child_count() > n then
            return node:parent():named_child(n) == node
        end
        return false
    end, force)

    query.add_predicate("is?", function(match, _, bufnr, pred)
        local locals = require "nvim-treesitter.locals"
        local node = first_node(match[pred[2]])
        if not node then
            return true
        end
        local _, _, kind = locals.find_definition(node, bufnr)
        return vim.tbl_contains({ unpack(pred, 3) }, kind)
    end, force)

    query.add_predicate("kind-eq?", function(match, _, _, pred)
        local node = first_node(match[pred[2]])
        if not node then
            return true
        end
        return vim.tbl_contains({ unpack(pred, 3) }, node:type())
    end, force)

    query.add_directive("set-lang-from-mimetype!", function(match, _, bufnr, pred, metadata)
        local node = first_node(match[pred[2]])
        if not node then
            return
        end
        local type_attr_value = vim.treesitter.get_node_text(node, bufnr)
        local configured = html_script_type_languages[type_attr_value]
        if configured then
            metadata["injection.language"] = configured
        else
            local parts = vim.split(type_attr_value, "/", {})
            metadata["injection.language"] = parts[#parts]
        end
    end, force)

    query.add_directive("set-lang-from-info-string!", function(match, _, bufnr, pred, metadata)
        local node = first_node(match[pred[2]])
        if not node then
            return
        end
        local alias = vim.treesitter.get_node_text(node, bufnr):lower()
        metadata["injection.language"] = vim.filetype.match { filename = "a." .. alias }
            or non_filetype_match_injection_language_aliases[alias]
            or alias
    end, force)

    query.add_directive("downcase!", function(match, _, bufnr, pred, metadata)
        local id = pred[2]
        local node = first_node(match[id])
        if not node then
            return
        end
        local text = vim.treesitter.get_node_text(node, bufnr, { metadata = metadata[id] }) or ""
        if not metadata[id] then
            metadata[id] = {}
        end
        metadata[id].text = string.lower(text)
    end, force)
end

local M = {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
        ensure_installed = {
            "bash",
            "html",
            "c",
            "cpp",
            "objc",
            "javascript",
            "json",
            "lua",
            "luadoc",
            "markdown",
            "markdown_inline",
            "python",
            "query",
            "regex",
            "tsx",
            "typescript",
            "vim",
            "vimdoc",
            "yaml",
            "java",
        },
    },
    config = function(_, opts)
        require("nvim-treesitter.configs").setup(opts)
        patch_query_handlers()
    end,
}

return M
