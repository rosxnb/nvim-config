-- LaTeX: VimTeX compiles with tectonic, zathura shows the PDF.
--
-- <leader>pp starts the live preview of the current project: it compiles,
-- opens zathura at the cursor once the PDF is built, and recompiles on every
-- save (zathura reloads the PDF by itself). Pressing it again stops that and
-- closes zathura; if you closed zathura yourself, it reopens it instead.
-- <leader>tv shows the cursor's spot in the PDF; Ctrl-click in zathura jumps
-- back to the source (SyncTeX, which needs zathura built with it: see README).
--
-- VimTeX's own mappings are under <leader>t: its default <localleader>l
-- prefix clashes with the LSP mappings, since localleader is also Space.
-- The LSP (texlab, formatting with tex-fmt) is in lspconfig.lua.

-- Projects with the preview on, keyed by their main .tex file:
--   { viewer = vim.SystemObj?, open_viewer = bool, pending = bool }
local live = {}

local function eval(expr)
    local ok, value = pcall(vim.api.nvim_eval, expr)
    return ok and value or nil
end

-- Main file of the current buffer's VimTeX project, nil outside one.
local function main_file()
    return eval "b:vimtex.tex"
end

-- Compile once, or, if a compile is still running, once it finishes, so a save
-- made mid-compile still reaches the PDF.
local function compile(state)
    if not main_file() then
        return
    end
    if eval "b:vimtex.compiler.is_running()" == 1 then
        state.pending = true
    else
        vim.cmd "VimtexCompileSS"
    end
end

-- zathura's forward search (editor -> PDF) reaches the open window over a
-- D-Bus session bus. macOS has none, and launchd keeps the socket of
-- Homebrew's dbus service to itself, so start a private bus on first use and
-- put its address in Neovim's environment, where zathura (and VimTeX) inherit
-- it. A DBUS_SESSION_BUS_ADDRESS you set yourself is used as is.
-- Returns whether a bus is available.
local bus -- vim.SystemObj of the dbus-daemon started here

local function ensure_bus()
    if vim.env.DBUS_SESSION_BUS_ADDRESS then
        return true
    end
    if vim.fn.executable "dbus-daemon" == 0 then
        return false
    end
    local address
    local ok, proc = pcall(vim.system, {
        "dbus-daemon",
        "--session",
        "--nofork",
        "--nopidfile",
        "--address=unix:tmpdir=/tmp",
        "--print-address=1",
    }, {
        stdout = function(_, data)
            address = address or (data and data:match "^(%S+)")
        end,
        stderr = false,
    }, function()
        vim.schedule(function()
            if bus and vim.env.DBUS_SESSION_BUS_ADDRESS == address then
                vim.env.DBUS_SESSION_BUS_ADDRESS = nil
            end
            bus = nil
        end)
    end)
    if not ok then
        return false
    end
    vim.wait(3000, function()
        return address ~= nil
    end, 10)
    if not address then
        proc:kill "sigterm"
        return false
    end
    bus = proc
    vim.env.DBUS_SESSION_BUS_ADDRESS = address
    return true
end

-- The cursor's position as zathura's --synctex-forward wants it. tectonic
-- records real paths (/private/tmp, not /tmp), so resolve symlinks.
local function cursor_position()
    local file = vim.api.nvim_buf_get_name(0)
    return ("%d:%d:%s"):format(vim.fn.line ".", vim.fn.col ".", vim.uv.fs_realpath(file) or file)
end

-- Run on Ctrl-click in zathura: a throwaway Neovim tells this one to jump there.
local function inverse_search_cmd()
    return ("%s --headless -c \"VimtexInverseSearch %%{line}:%%{column} '%%{input}'\""):format(
        vim.fn.shellescape(vim.v.progpath)
    )
end

-- zathura is started here, not with :VimtexView, so the preview can close it
-- again and doesn't open a second one. Returns whether a viewer shows the PDF.
local function open_viewer(state, pdf)
    if state.viewer then
        return true
    end
    if not pdf or vim.fn.filereadable(pdf) == 0 then
        return false
    end
    local cmd = { "zathura", "-x", inverse_search_cmd() }
    -- Without a bus, --synctex-forward makes zathura exit instead of opening.
    if ensure_bus() then
        vim.list_extend(cmd, { "--synctex-forward", cursor_position() })
    end
    table.insert(cmd, pdf)
    local proc
    local ok, err = pcall(function()
        proc = vim.system(cmd, { stdout = false, stderr = false }, function()
            vim.schedule(function()
                if state.viewer == proc then
                    state.viewer = nil
                end
            end)
        end)
    end)
    if not ok then
        vim.notify("Could not start zathura: " .. tostring(err), vim.log.levels.ERROR)
        return false
    end
    state.viewer = proc
    return true
end

-- VimTeX finds warnings in tectonic's log but not errors: its parser expects
-- pdflatex's -file-line-error format ("doc.tex:3: msg") and tectonic can't
-- write that, so a failed build looks like a success with an empty quickfix
-- list. tectonic's own output names file and line ("error: doc.tex:3: msg"),
-- so take the errors from there. VimTeX appends every compile's output to one
-- file; remember where the current compile's part starts.
local output_start = {}

local function mark_output_start()
    local output = eval "b:vimtex.compiler.output"
    if output then
        output_start[output] = vim.fn.filereadable(output) == 1 and #vim.fn.readfile(output) or 0
    end
end

-- Put the errors of the compile that just finished in the quickfix list.
-- Returns whether there were any.
local function show_tectonic_errors()
    local output = eval "b:vimtex.compiler.output"
    if not output or vim.fn.filereadable(output) == 0 then
        return false
    end
    local root, main = eval "b:vimtex.root", eval "b:vimtex.tex"
    local located, other = {}, {}
    local lines = vim.fn.readfile(output)
    for i = (output_start[output] or 0) + 1, #lines do
        local file, lnum, text = lines[i]:match "^error: (.-):(%d+): (.*)$"
        if file then
            if file:sub(1, 1) ~= "/" then
                file = root .. "/" .. file
            end
            -- named as written in \input{chapters/one}, maybe without .tex
            if vim.fn.filereadable(file) == 0 and vim.fn.filereadable(file .. ".tex") == 1 then
                file = file .. ".tex"
            end
            table.insert(located, { filename = file, lnum = tonumber(lnum), text = text, type = "E" })
        elseif lines[i]:match "^error: " then
            -- e.g. a package that couldn't be downloaded
            table.insert(other, { filename = main, text = lines[i]:sub(8), type = "E" })
        end
    end
    -- Unlocated lines are mostly tectonic repeating that the engine failed.
    local items = #located > 0 and located or other
    if #items == 0 then
        return false
    end
    -- Replace VimTeX's own (empty) list rather than whatever list you had open.
    local own = vim.fn.getqflist({ title = 1 }).title:match "VimTeX"
    vim.fn.setqflist({}, own and "r" or " ", { title = "VimTeX errors (tectonic)", items = items })
    local win = vim.api.nvim_get_current_win()
    vim.cmd "botright copen"
    vim.api.nvim_set_current_win(win)
    return true
end

local function toggle_preview()
    local main = main_file()
    if not main then
        vim.notify("Not part of a LaTeX project", vim.log.levels.WARN)
        return
    end
    local state = live[main]
    -- Off if zathura is open or about to be (e.g. the document doesn't compile
    -- yet); if you closed zathura yourself, fall through and reopen it.
    if state and (state.viewer or state.open_viewer) then
        if state.viewer then
            state.viewer:kill "sigterm"
        end
        live[main] = nil
        vim.notify "LaTeX preview off"
        return
    end
    state = state or {}
    live[main] = state
    state.open_viewer = true
    compile(state)
end

-- Show the cursor's spot in the open PDF; start the preview if it's off
-- (zathura then opens at the cursor once the PDF is built).
local function forward_search()
    local state = live[main_file() or ""]
    if not (state and state.viewer) then
        if not (state and state.open_viewer) then
            toggle_preview()
        end
        return
    end
    if not ensure_bus() then
        vim.notify("No D-Bus session bus: can't reach zathura", vim.log.levels.WARN)
        return
    end
    vim.system({
        "zathura",
        "--synctex-pid",
        tostring(state.viewer.pid),
        "--synctex-forward",
        cursor_position(),
        eval "b:vimtex.compiler.get_file('pdf')",
    }, { stdout = false, stderr = false })
end

local function setup_autocmds()
    local group = vim.api.nvim_create_augroup("rosxnb_latex", { clear = true })

    vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "tex",
        callback = function(args)
            vim.keymap.set("n", "<leader>pp", toggle_preview, { buffer = args.buf, desc = "Toggle LaTeX preview" })
            vim.keymap.set("n", "<leader>tv", forward_search, { buffer = args.buf, desc = "Show cursor in PDF" })
        end,
    })

    vim.api.nvim_create_autocmd("BufWritePost", {
        group = group,
        pattern = { "*.tex", "*.bib" },
        callback = function(args)
            vim.api.nvim_buf_call(args.buf, function()
                local state = live[main_file() or ""]
                if state then
                    compile(state)
                end
            end)
        end,
    })

    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VimtexEventCompileStarted",
        callback = mark_output_start,
    })

    -- VimTeX fires these in a buffer of the project that was compiled.
    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = { "VimtexEventCompileSuccess", "VimtexEventCompileFailed" },
        callback = function(args)
            local failed = show_tectonic_errors() or args.match == "VimtexEventCompileFailed"
            local state = live[main_file() or ""]
            if not state then
                return
            end
            if not failed and state.open_viewer then
                state.open_viewer = not open_viewer(state, eval "b:vimtex.compiler.get_file('pdf')")
            end
            if state.pending then
                state.pending = false
                -- The compile job is still finishing inside this callback.
                local buf = vim.api.nvim_get_current_buf()
                vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(buf) then
                        vim.api.nvim_buf_call(buf, function()
                            compile(state)
                        end)
                    end
                end)
            end
        end,
    })

    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = group,
        callback = function()
            for _, state in pairs(live) do
                if state.viewer then
                    state.viewer:kill "sigterm"
                end
            end
            if bus then
                bus:kill "sigterm"
            end
        end,
    })
end

return {
    "lervag/vimtex",
    -- VimTeX loads itself per filetype; lazy-loading it breaks it (see its README).
    lazy = false,
    init = function()
        vim.g.vimtex_compiler_method = "tectonic"
        vim.g.vimtex_compiler_silent = 1 -- no "compiling…/completed" on every save
        vim.g.vimtex_view_method = "zathura_simple"
        vim.g.vimtex_view_automatic = 0 -- <leader>pp opens zathura itself
        vim.g.vimtex_quickfix_open_on_warning = 0 -- only open the quickfix list for errors
        vim.g.vimtex_mappings_prefix = "<localleader>t"
        -- Read .bib files in Lua: the default shells out to bibtex, which
        -- tectonic doesn't install (it has BibTeX built in).
        vim.g.vimtex_parser_bib_backend = "lua"
    end,
    config = setup_autocmds,
}
