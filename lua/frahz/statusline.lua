local M = {}
local api = vim.api

local modes = {
    n = "NORMAL", i = "INSERT", R = "REPLACE", c = "COMMAND", t = "TERMINAL",
    v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
    s = "SELECT", S = "S-LINE", ["\19"] = "S-BLOCK",
}

-- LSP status consumes queued progress. Keep it visible across redraws.
local progress = ""
local timer
api.nvim_create_autocmd("LspProgress", {
    callback = function()
        local message = vim.lsp.status()
        if message == "" then return end
        progress = message
        vim.cmd.redrawstatus()
        if timer then timer:close() end
        timer = vim.defer_fn(function()
            timer = nil
            progress = ""
            vim.cmd.redrawstatus()
        end, 2000)
    end,
})

local function literal(text, limit)
    text = vim.fn.strtrans(text)
    if vim.fn.strdisplaywidth(text) > limit then
        text = vim.fn.strcharpart(text, 0, limit - 1) .. "…"
    end
    return (text:gsub("%%", "%%%%"))
end

local function git(buf)
    local stats = vim.b[buf].gitsigns_status_dict
    if not stats or not stats.head or stats.head == "" then return "" end
    local parts = { "%$Keyword$ %*" .. literal(stats.head, 20) }
    local function count(value, sign, group)
        if value and value > 0 then
            parts[#parts + 1] = "%$" .. group .. "$" .. sign .. value .. "%*"
        end
    end
    count(stats.added, "+", "Added")
    count(stats.changed, "~", "Changed")
    count(stats.removed, "-", "Removed")
    return table.concat(parts, " ")
end

function M.render()
    local win = vim.g.statusline_winid
    if win ~= api.nvim_get_current_win() then return "" end

    local buf = api.nvim_win_get_buf(win)
    local width = api.nvim_win_get_width(win)
    local mode = vim.fn.mode():sub(1, 1)
    local label = modes[mode] or mode
    local left = { width < 50 and label:sub(1, 1) or label }
    if width >= 85 then
        local branch = git(buf)
        if branch ~= "" then left[#left + 1] = branch end
    end
    if width >= 55 then
        local diagnostics = vim.diagnostic.status(buf)
        if diagnostics ~= "" then left[#left + 1] = diagnostics end
    end

    local file = width >= 65 and "%0{expand('%:p:h:t')}/%t" or "%t"
    if vim.bo[buf].buftype ~= "" or api.nvim_buf_get_name(buf) == "" then file = "%t" end
    if MiniIcons and width >= 50 then
        file = MiniIcons.get("filetype", vim.bo[buf].filetype) .. " ∙ " .. file
    end

    local right = "%l:%c"
    if width >= 65 and (progress == "" or width >= 115) then
        right = "%p%% ── " .. right .. " ── 󰌒  %0{shiftwidth()}"
    end
    if progress ~= "" and width >= 60 then
        right = "%$Comment$" .. literal(progress, math.floor(width / 5)) .. "%* ── " .. right
    end
    return " " .. table.concat(left, " ── ") .. " %=%< " .. file .. "%m%r %= " .. right .. " "
end

vim.opt.fillchars:append({ stl = "─", stlnc = "─" })
vim.opt.showmode = false
vim.opt.laststatus = 2
vim.opt.statusline = "%!v:lua.require'frahz.statusline'.render()"

return M
