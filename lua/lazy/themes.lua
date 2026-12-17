return {
    {
        "catppuccin",
        lazy = false,
        priority = 1200,
        after = function()
            require("catppuccin").setup({
                flavour = "mocha",
                no_italic = true,
                custom_highlights = function(colors)
                    return {
                        StatusLine = { fg = colors.text, bg = colors.base },
                        StatusLineNC = { fg = colors.surface1, bg = colors.base },
                        FzfLuaNormal = { link = "Normal" },
                        FzfLuaBorder = { fg = colors.blue, bg = colors.base },
                        FzfLuaTitle = { fg = colors.subtext0, bg = colors.base },
                        FzfLuaLivePrompt = { link = "FzfLuaFzfPrompt" },
                    }
                end,
                lsp_styles = { inlay_hints = { background = false } },
                integrations = { blink_cmp = true, fzf = true, mini = true, rainbow_delimiters = true },
            })
            vim.cmd.colorscheme("catppuccin-nvim")
        end
    },
}
