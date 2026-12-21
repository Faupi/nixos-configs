{ config, lib, pkgs, ... }: {
  home.packages = with pkgs; [
    update-nix-fetchgit
    nurl
    tree
    inotify-tools
    tldr
    btop
    devenv
  ];

  programs = {
    oh-my-posh = {
      enable = true;
      package = with pkgs;
        oh-my-posh;
      # TODO: Rework awfulness with nix-shell templates (it's too specific with order) - maybe a dedicated command segment with a script built via nix would be nice
      settings = with builtins; fromJSON (unsafeDiscardStringContext (readFile ./oh-my-posh.json));
      enableZshIntegration = true;
    };

    # Fuzzy finder 
    fzf = {
      enable = true;
      package = with pkgs;
        fzf;
      enableZshIntegration = true;
    };

    # Smarter cd
    zoxide = {
      enable = true;
      package = with pkgs;
        zoxide;
      enableZshIntegration = true;
      options = [
        "--cmd cd"
      ];
    };

    # History search
    atuin = {
      enable = true;
      enableZshIntegration = true;
      flags = [ "--disable-ctrl-r" ];
    };

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

    eza = {
      enable = true;
      package = pkgs.eza;
      enableZshIntegration = true;
      colors = "always";
      extraOptions = [
        "--group-directories-first"
        "--header"
      ];
    };

    zsh = {
      enable = true;
      package = with pkgs;
        zsh;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      dotDir = "${config.xdg.configHome}/zsh";

      shellAliases = {
        ".." = "cd ..";
        ls = "eza";
      };

      initContent = ''
        export PATH=${config.home.homeDirectory}/.local/bin:$PATH

        ${lib.getExe config.programs.oh-my-posh.package} disable notice
        ${lib.getExe (with pkgs; any-nix-shell)} zsh | source /dev/stdin
        source ${./shell-lib/functions.sh}
        source ${./shell-lib/terminal-title.zsh}
        source ${./shell-lib/kitty-ssh.sh}
        source ${./shell-lib/zsh-keybinds.zsh}
        source ${./shell-lib/zsh-nvm.zsh}
      '';

      sessionVariables = {
        FZF_DEFAULT_OPTS = "--height=20% --info=inline-right --reverse --header-first";
      };
    };

    fastfetch = {
      enable = true;
      settings = {
        modules = [
          "title"
          "separator"
          "os"
          "kernel"
          "uptime"
          "break"
          "host"
          "cpu"
          "gpu"
          "memory"
          "swap"
          "display"
          "break"
          {
            type = "terminal";
            format = "{pretty-name} {version} {#37}█{#97}█ {#36}█{#96}█ {#35}█{#95}█ {#34}█{#94}█ {#33}█{#93}█ {#32}█{#92}█ {#31}█{#91}█ {#30}█{#90}█";
          }
          "shell"
          "packages"
          "de"
          "wm"
          "break"
        ];
      };
    };
  };
}
