return {
    "stevearc/oil.nvim",
    dependencies = "nvim-tree/nvim-web-devicons",

    keys = {
        {
            "<leader>eo",
            function()
                require("oil").toggle_float(nil, {
                    preview = {},
                })
            end,
            desc = "Open oil in floating window",
        },
    },

    config = function()
        local oil = require("oil")

        oil.setup({
            watch_for_changes = true,
            default_file_explorer = false,
            skip_confirm_for_simple_edits = true,

            columns = {
                "icon",
                "size",
            },

            view_options = {
                show_hidden = true,
                natural_order = true,

                is_always_hidden = function(name, _)
                    return name == ".." or name == ".git"
                end,
            },

            float = {
                padding = 3,

                max_width = 0.7,
                max_height = 0.6,

                border = "solid",

                win_options = {
                    wrap = true,
                    number = false,
                    relativenumber = false,
                    colorcolumn = "",
                    winblend = 10,
                },

                get_win_title = function(winid)
                    local bufnr = vim.api.nvim_win_get_buf(winid)
                    local dir = require("oil").get_current_dir(bufnr)
                    if dir then
                        return vim.fn.fnamemodify(dir, ":~:.")
                    else
                        return vim.api.nvim_buf_get_name(0)
                    end
                end,
            },

            preview_win = {
                preview_method = "scratch",

                win_options = {
                    wrap = false,
                    winblend = 10,
                },
            },

            use_default_keymaps = false,
            keymaps = {
                ["g?"] = { "actions.show_help", mode = "n" },
                ["g."] = { "actions.toggle_hidden", mode = "n" },

                ["<BS>"] = { "actions.parent", mode = "n" },

                ["s"] = { "actions.select", opts = { horizontal = true } },
                ["S"] = { "actions.select", opts = { vertical = true } },
                ["<CR>"] = "actions.select",

                ["<Up>"] = "actions.preview_scroll_up",
                ["<Down>"] = "actions.preview_scroll_down",

                ["q"] = "actions.close",
                ["<Esc>"] = "actions.close",
                ["<C-c>"] = "actions.close",

                ["<C-p>"] = "actions.preview",
            },
        })
    end,
}
