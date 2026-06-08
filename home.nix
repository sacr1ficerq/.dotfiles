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
	    nerd-fonts.jetbrains-mono
    ];
    
    programs.alacritty = {
        enable = true;

        package = config.lib.nixGL.wrap pkgs.alacritty;
        settings = {
            window = {
                padding = { x = 12; y = 12; };
                dynamic_padding = true;
                opacity = 0.95;
                blur = true;
            };

            scrolling.history = 10000;

            font = {
                normal = { family = "JetBrainsMono Nerd Font"; style = "Regular"; };
                bold = { family = "JetBrainsMono Nerd Font"; style = "Bold"; };
                size = 11.0;
            };

            colors = {
                primary = {
                    background = "#1a1b26"; # Tokyo Night Dark
                        foreground = "#a9b1d6";
                };
                normal = {
                    black = "#32344a"; red = "#f7768e"; green = "#9ece6a"; yellow = "#e0af68";
                    blue = "#7aa2f7"; magenta = "#bb9af7"; cyan = "#7dcfff"; white = "#a9b1d6";
                };
                bright = {
                    black = "#444b6a"; red = "#ff7a93"; green = "#b9f27c"; yellow = "#ff9e64";
                    blue = "#7da6ff"; magenta = "#bb9af7"; cyan = "#0db9d7"; white = "#c0caf5";
                };
            };
        };
    };

    programs.neovim = {
        enable = true;
        defaultEditor = true;
    };
    xdg.configFile."nvim".source = ./nvim-dotfiles;
}
