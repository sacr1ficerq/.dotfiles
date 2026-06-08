{ pkgs, nixgl, config, ...}: {
    home.username = "cloexec";
    home.homeDirectory = "/home/cloexec";
    home.stateVersion = "26.11"; # intial
    
    programs.home-manager.enable = true;

    targets.genericLinux.nixGL = {
        packages = nixgl.packages.${pkgs.stdenv.hostPlatform.system};
        defaultWrapper = "nvidia"; 
    };

    home.packages = with pkgs; [
        ripgrep
        fd
        fzf
        git
        vim
        wget
        curl
        ranger
        lsd
        nodejs
        nerd-fonts.jetbrains-mono
        nerd-fonts.sauce-code-pro
    ];

    programs.bash = {
        enable = true;
        historyControl = [ "ignoreboth" ];
        historySize = 10000;
        historyFileSize = 20000;
        shellOptions = [
            "checkwinsize"
            "globstar"
            "histappend"
        ];

        shellAliases = {
            ls = "ls --color=auto";
            dir = "dir --color=auto";
            grep = "grep --color=auto";
            fgrep = "fgrep --color=auto";
            egrep = "egrep --color=auto";
            ll = "ls -alF";
            la = "ls -A";
            l = "lsd";
            r = "ranger_cd";
            "ssh-init" = "eval $(ssh-agent -s); ssh-add ~/.ssh/id_ed25519_cloexec";
        };

        sessionVariables = {
            EDITOR = "nvim";
            GCC_COLORS = "error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01";
            # http_proxy = "http://127.0.0.1:12334";
            # https_proxy = "http://127.0.0.1:12334";
            # HTTP_PROXY = "http://127.0.0.1:12334";
            # HTTPS_PROXY = "http://127.0.0.1:12334";
        };

        initExtra = ''
            [ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

            if [ -z "''${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
                debian_chroot=$(cat /etc/debian_chroot)
            fi

            if [ -x /usr/bin/dircolors ]; then
                test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
            fi

            ranger_cd () {
                tempfile="$(mktemp)"
                /usr/bin/ranger --choosedir="$tempfile" "''${@}"
                if [ -f "$tempfile" ]; then
                    TARGET_DIRECTORY="$(cat "$tempfile")"
                    rm -f "$tempfile"
                    if [ -d "$TARGET_DIRECTORY" ]; then
                        cd "$TARGET_DIRECTORY"
                    fi
                fi
            }

            if ! shopt -oq posix; then
                if [ -f /usr/share/bash-completion/bash_completion ]; then
                    . /usr/share/bash-completion/bash_completion
                elif [ -f /etc/bash_completion ]; then
                    . /etc/bash_completion
                fi
            fi

            bind '"\t":menu-complete'
            bind "set show-all-if-ambiguous on"
            bind "set completion-ignore-case on"
            bind "set menu-complete-display-prefix on"

            PS1='kitsune\[\033[33m\] \W \$\[\033[34m\] '
        '';
    };

    programs.kitty = {
        enable = true;
        package = config.lib.nixGL.wrap pkgs.kitty;
        font = {
            name = "SauceCodePro Nerd Font";
            size = 18.0;
        };
        settings = {
            allow_remote_control = "yes";
            bold_font = "auto";
            bold_italic_font = "auto";
            dim_opacity = "0.9";
            dynamic_background_opacity = "yes";
            editor = "nvim";
            graphics_backend = "gl";
            initial_window_height = "20c";
            initial_window_width = "60c";
            italic_font = "auto";
            remember_window_size = "no";
            scrollback_pager = "nvim +\"source ~/.config/kitty/vi-mode.lua\"";
            tab_bar_min_tabs = 1;
            background_opacity = "0.9";
            background_image_layout = "tiled";
            background_tint = "0.8";

            foreground = "#e0def4";
            background = "#191724";
            selection_foreground = "#e0def4";
            selection_background = "#403d52";
            cursor = "#524f67";
            cursor_text_color = "#e0def4";
            url_color = "#c4a7e7";
            active_tab_foreground = "#e0def4";
            active_tab_background = "#26233a";
            inactive_tab_foreground = "#6e6a86";
            inactive_tab_background = "#191724";
            active_border_color = "#31748f";
            inactive_border_color = "#403d52";
            color0 = "#26233a";
            color1 = "#eb6f92";
            color2 = "#31748f";
            color3 = "#f6c177";
            color4 = "#9ccfd8";
            color5 = "#c4a7e7";
            color6 = "#ebbcba";
            color7 = "#e0def4";
            color8 = "#6e6a86";
            color9 = "#eb6f92";
            color10 = "#31748f";
            color11 = "#f6c177";
            color12 = "#9ccfd8";
            color13 = "#c4a7e7";
            color14 = "#ebbcba";
            color15 = "#e0def4";
        };
        keybindings = {
            "alt+s" = "show_scrollback";
            "caps_lock" = "send_key escape";
            "kitty_mod+enter" = "new_window";
            "kitty_mod+y" = "launch --cwd=current nvim .";
            "kitty_mod+l" = "next_tab";
            "kitty_mod+h" = "previous_tab";
            "kitty_mod+t" = "new_tab_with_cwd";
            "kitty_mod+q" = "close_tab";
            "kitty_mod+." = "move_tab_forward";
            "kitty_mod+," = "move_tab_backward";
            "kitty_mod+alt+t" = "set_tab_title";
            "kitty_mod+tab" = "next_layout";
            "kitty_mod+equal" = "change_font_size all +2.0";
            "kitty_mod+minus" = "change_font_size all -2.0";
            "alt+h" = "send_text all \\x1b[D";
            "alt+j" = "send_text all \\x1b[B";
            "alt+k" = "send_text all \\x1b[A";
            "alt+l" = "send_text all \\x1b[C";
            "kitty_mod+a>m" = "set_background_opacity +0.1";
            "kitty_mod+a>l" = "set_background_opacity -0.1";
            "kitty_mod+r" = "load_config_file";
        };
        environment = {
            __GLX_VENDOR_LIBRARY_NAME = "nvidia";
            __NV_PRIME_RENDER_OFFLOAD = "1";
        };
    };

    xdg.configFile."kitty/vi-mode.lua".text = ''
        local api = vim.api
        local orig_buf = api.nvim_get_current_buf()
        local term_buf = api.nvim_create_buf(false, true)
        api.nvim_set_current_buf(term_buf)
        vim.bo.scrollback = 100000
        local term_chan = api.nvim_open_term(0, {})
        api.nvim_chan_send(term_chan, table.concat(api.nvim_buf_get_lines(orig_buf, 0, -1, true), "\r\n"))
        vim.fn.chanclose(term_chan)
        api.nvim_buf_set_lines(orig_buf, 0, -1, true, api.nvim_buf_get_lines(term_buf, 0, -1, true))
        api.nvim_set_current_buf(orig_buf)
        api.nvim_buf_delete(term_buf, { force = true })
        vim.bo.modified = false
        api.nvim_win_set_cursor(0, {api.nvim_buf_line_count(0), 0})
    '';

    programs.neovim = {
        enable = true;
        defaultEditor = true;
    };
    xdg.configFile."nvim".source = ./nvim-dotfiles;
}
