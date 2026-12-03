{ pkgs, ... }: {
  home.packages = with pkgs; [
    ibm-plex
    (google-fonts.override {
      fonts = [ "Outfit" ];
    })
    twitter-color-emoji
    cascadia-code
  ];

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      serif = [
        "IBM Plex Serif"
        "Cascadia Code NF"
        "Twitter Color Emoji"
      ];
      sansSerif = [
        "Outfit"
        "Cascadia Code NF"
        "Twitter Color Emoji"
      ];
      emoji = [ "Twitter Color Emoji" ];
      monospace = [ "Cascadia Mono NF SemiBold" ];
    };
  };

  gtk.font = {
    name = "Outfit";
    size = 12;
  };

  qt.qt6ctSettings.Fonts = {
    # Push thin weight, as "Regular" is even lighter than Thin, making it impossible to read.
    # NOTE: Only some apps really resolve weight on their own and pick the right one, so this is pretty necessary.
    # NOTE: Double quotation is required.
    general = "\"Outfit,12,-1,5,25,0,0,0,0,0\"";
  };
}
