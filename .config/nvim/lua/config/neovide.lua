return function()
    if not vim.g.neovide then
        return
    end

    vim.o.guifont = "JetBrainsMono Nerd Font Mono"
    vim.g.neovide_scale_factor = 0.80
    vim.g.neovide_opacity = 0.95
    vim.g.neovide_cursor_animation_length = 0.13
    vim.g.neovide_cursor_vfx_mode = "railgun"
    vim.g.neovide_refresh_rate = 144
    vim.g.neovide_refresh_rate_idle = 5
    vim.g.neovide_remember_window_size = true
    vim.g.neovide_input_macos_option_key_is_meta = "only_left"
end
