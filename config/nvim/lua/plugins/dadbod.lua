local function find_dbout()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "dbout" then
            return win
        end
    end

    return nil
end

local function close_dbout()
    local win = find_dbout()
    if win then
        vim.api.nvim_win_close(win, true)
    else
        vim.notify("Database result window not found!", vim.log.levels.INFO)
    end
end

local function focus_dbout()
    local win = find_dbout()
    if win then
        vim.api.nvim_set_current_win(win)
    else
        vim.notify("Database result window not found!", vim.log.levels.INFO)
    end
end

return {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
        {
            "tpope/vim-dadbod",
            lazy = true,
        },

        {
            "kristijanhusak/vim-dadbod-completion",
            lazy = true,
            ft = { "sql", "mysql", "plsql" },
        },
    },

    cmd = {
        "DBUI",
        "DBUIToggle",
        "DBUIAddConnection",
        "DBUIFindBuffer",
    },

    keys = {
        {
            "<leader>so",
            "<cmd>DBUIToggle<cr>",
            desc = "toggle drawer",
        },

        {
            "<leader>sa",
            "<cmd>DBUIAddConnection<cr>",
            desc = "add connection",
        },

        {
            "<leader>sr",
            focus_dbout,
            desc = "focus result window",
        },

        {
            "<leader>sc",
            close_dbout,
            desc = "close result window",
        },
    },

    init = function()
        local utils = require("core.utils")

        vim.g.db_ui_win_position = "right"
        vim.g.db_ui_use_nerd_fonts = 1

        vim.g.db_ui_env_variable_url = "DATABASE_URL"
        vim.g.db_ui_env_variable_name = "DATABASE_NAME"

        vim.g.db_ui_save_location = "~/.local/share/db_ui"
        vim.g.db_ui_execute_on_save = 0

        vim.g.db_ui_use_nvim_notify = 1
        vim.g.db_ui_disable_info_notifications = 1

        vim.api.nvim_create_autocmd("User", {
            group = vim.api.nvim_create_augroup("DbuiWindow", { clear = true }),
            pattern = "DBUIOpened",
            callback = function()
                if vim.bo.filetype ~= "dbui" then
                    return
                end

                local wo = vim.wo[0][0]
                wo.foldcolumn = "0"
                wo.number = false
                wo.relativenumber = false
                wo.signcolumn = "no"
                wo.statuscolumn = ""
                wo.cursorline = true
                wo.wrap = false
            end,
            desc = "Window options for the DBUI sidebar",
        })

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("DadbodCmp", { clear = true }),
            pattern = { "sql", "mysql", "plsql" },
            callback = function()
                local cmp = utils.safe_require("cmp")
                if cmp then
                    cmp.setup.buffer({
                        sources = {
                            { name = "vim-dadbod-completion" },
                            { name = "buffer" },
                            { name = "async_path" },
                        },
                    })
                end
            end,
            desc = "Use dadbod completion in SQL buffers",
        })

        vim.g.db_ui_disable_mappings_sql = 1
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("DbuiSqlKeys", { clear = true }),
            pattern = { "sql", "mysql", "plsql" },
            callback = function(ev)
                local function map(mode, lhs, plug, desc)
                    vim.keymap.set(mode, lhs, plug, {
                        buffer = ev.buf,
                        remap = true, -- necessário para <Plug>
                        silent = true,
                        desc = desc,
                    })
                end

                map("n", "<leader>se", "<Plug>(DBUI_ExecuteQuery)", "DB: execute query")
                map("v", "<leader>se", "<Plug>(DBUI_ExecuteQuery)", "DB: execute query")

                map("n", "<C-CR>", "vip<Plug>(DBUI_ExecuteQuery)", "DB: execute query under cursor")
                map("i", "<C-CR>", "<C-o>vip<Plug>(DBUI_ExecuteQuery)", "DB: execute query under cursor")
                map("v", "<C-CR>", "<Plug>(DBUI_ExecuteQuery)", "DB: execute selected query")

                map("n", "<leader>ss", "<Plug>(DBUI_SaveQuery)", "DB: save query")
                map("n", "<leader>sb", "<Plug>(DBUI_EditBindParameters)", "DB: edit bind parameters")
            end,
            desc = "Dadbod keymaps for SQL buffers",
        })

        vim.api.nvim_create_autocmd("FileType", {
            pattern = "dbout",
            callback = function(ev)
                vim.keymap.set("n", "q", "<cmd>close<cr>", {
                    buffer = ev.buf,
                    silent = true,
                })

                local wo = vim.wo[0][0]
                wo.foldcolumn = "0"
                wo.number = false
                wo.relativenumber = false
                wo.signcolumn = "no"
                wo.statuscolumn = ""
                wo.cursorline = true
                wo.wrap = false
            end,
        })

        local tmp_counter = 0
        vim.g.Db_ui_buffer_name_generator = function(opts)
            tmp_counter = tmp_counter + 1
            local suffix = ("%d-%d"):format(os.time(), tmp_counter)

            if opts.table == "" then
                return "dbui-tmp-" .. suffix
            end

            return ("dbui-tmp-%s-%s"):format(opts.table, suffix)
        end
    end,
}
