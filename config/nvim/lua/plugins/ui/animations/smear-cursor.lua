return {
    "sphamba/smear-cursor.nvim",
    config = function()
        require("smear_cursor").setup({
            time_interval = 16,

            legacy_computing_symbols_support = true,
            legacy_computing_symbols_support_vertical_bars = true,

            cursor_color = "none",

            stiffness = 0.4,
            trailing_stiffness = 0.3,
            trailing_exponent = 0.1,

            stiffness_insert_mode = 0.25,
            trailing__stiffness_insert_mode = 0.25,

            filetypes_disabled = { "neo-tree" },
        })
    end,
}
