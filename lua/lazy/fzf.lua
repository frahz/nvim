return {
  {
    "fzf-lua",
    event = "DeferredUIEnter",
    after = function()
      local fzf = require("fzf-lua")
      fzf.setup({
        "default",
        fzf_colors = true,
        winopts = function(opts)
          opts = opts or {}
          return {
            backdrop = 100,
            border = "single",
            width = math.floor(math.min(vim.o.columns - 4, (opts.previewer and 0.8 or 0.6) * vim.o.columns)),
          }
        end,
        fzf_opts = {
          ["--layout"] = "reverse-list",
          ["--info"] = "inline-right",
          ["--no-separator"] = "",
        },
        file_icon_padding = " ",
        prompt = " ",
        previewer = "builtin",
        files = {
          cwd_prompt = false,
          previewer = false,
          git_icons = false,
        },
        grep_curbuf = {
          winopts = {
            treesitter = true,
          },
        },
        keymaps = { previewer = false, },
      })

      fzf.register_ui_select()

      local map = function(mode, shortcut, command, opt)
        opt = opt or { noremap = true, silent = true }
        vim.keymap.set(mode, shortcut, command, opt)
      end

      map("n", "<leader><leader>", fzf.files)
      map("n", "<leader>fw", fzf.live_grep)
      map("n", "<leader>fh", fzf.help_tags)
      map("n", "<leader>fc", fzf.git_commits)
      map("n", "<leader>fd", fzf.diagnostics_document)
      map("n", "<leader>f/", fzf.grep_curbuf)
    end,
  },
}
