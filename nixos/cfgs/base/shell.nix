{ config, pkgs, ... }: {
  users.defaultUserShell = pkgs.zsh;
  environment = {
    shells = [ config.users.defaultUserShell ];
    pathsToLink = [
      "/share/zsh" # Auto-completion
    ];
    enableAllTerminfo = true; # Terminal info for e.g. kitty
  };
  programs.command-not-found.enable = true;
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableBashCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
  };

  # Password feedback for sudo
  security.sudo.extraConfig = ''
    Defaults pwfeedback
  '';

  # Nano unified
  programs.nano.nanorc = ''
    set tabstospaces
    set tabsize 2
  '';
}
