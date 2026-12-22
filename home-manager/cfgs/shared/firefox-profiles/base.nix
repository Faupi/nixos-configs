{ lib, pkgs, fop-utils, config, ... }:
with lib; {
  id = mkDefault 0;
  isDefault = mkDefault false;

  #region Preferences
  settings = fop-utils.recursiveMerge [
    # Startup
    {
      "app.normandy.first_run" = false;
      "doh-rollout.doneFirstRun" = true;
      "browser.eme.ui.firstContentShown" = true;
      "trailhead.firstrun.didSeeAboutWelcome" = true;
      "browser.shell.didSkipDefaultBrowserCheckOnFirstRun" = true;
    }

    # Desktop
    {
      # Use XDG portal where possible
      "widget.use-xdg-desktop-portal.file-picker" = 1;
      "widget.use-xdg-desktop-portal.location" = 1;
      "widget.use-xdg-desktop-portal.mime-handler" = 1;
      "widget.use-xdg-desktop-portal.native-messaging" = 1;
      "widget.use-xdg-desktop-portal.native-messaging-proxy" = 1;
      "widget.use-xdg-desktop-portal.notification" = 1;
      "widget.use-xdg-desktop-portal.open-uri" = 1;
      "widget.use-xdg-desktop-portal.settings" = 1;
    }

    # Updates
    {
      "app.update.auto" = false;
      "app.update.checkInstallTime" = false;
      "extensions.update.enabled" = false;
      "extensions.update.autoUpdateDefault" = false;
    }

    # Zen options
    {
      "zen.workspaces.enabled" = false;
      "zen.workspaces.show-workspace-indicator" = false;
      "zen.view.use-single-toolbar" = false;
      "zen.view.sidebar-expanded" = true;
      "zen.view.sidebar-collapsed.hide-mute-button" = false; # Currently buggy, hides active playing icon too
      "zen.view.compact.should-enable-at-startup" = true;
      "zen.keyboard.shortcuts.override-page-shortcuts" = false; # Let websites override shortcuts so shit like CTRL+I for italics works. Wish I could just disable the browser ones as a whole easily, too bad!
    }

    # Telemetry
    {
      "devtools.onboarding.telemetry.logged" = false;
      "browser.newtabpage.activity-stream.feeds.telemetry" = false;
      "browser.newtabpage.activity-stream.telemetry" = false;
      "browser.ping-centre.telemetry" = false;
      "toolkit.telemetry.enabled" = false;
      "toolkit.telemetry.firstShutdownPing.enabled" = false;
      "toolkit.telemetry.hybridContent.enabled" = false;
      "toolkit.telemetry.newProfilePing.enabled" = false;
      "toolkit.telemetry.reportingpolicy.firstRun" = false;
      "toolkit.telemetry.shutdownPingSender.enabled" = false;
      "toolkit.telemetry.unified" = false;
      "toolkit.telemetry.updatePing.enabled" = false;
      "toolkit.telemetry.archive.enabled" = false;
      "toolkit.telemetry.bhrPing.enabled" = false;
      "datareporting.healthreport.uploadEnabled" = false;
      "datareporting.policy.dataSubmissionEnabled" = false;
      "datareporting.sessions.current.clean" = true;
    }

    # Translator
    {
      "browser.translations.automaticallyPopup" = false;
      "browser.translations.neverTranslateLanguages" = "cs";
      "browser.translations.panelShown" = true;
    }

    # Search
    {
      "browser.urlbar.showSearchSuggestionsFirst" = false; # Firefox suggestions (bookmarks, history, ...) on top
      "places.frecency.bookmarkVisitBonus" = 2000; # Highest priority to frequently used bookmarks
      "places.frecency.unvisitedBookmarkBonus" = 500; # Lower priority for other bookmarks (still important)
    }

    # Permissions
    {
      "permissions.default.desktop-notification" = 0; # Let sites ask for notifications perms
    }

    # New tab page
    {
      "browser.newtabpage.activity-stream.weather.temperatureUnits" = "c";
      "browser.newtabpage.activity-stream.weather.display" = "detailed";
    }

    # Tab unloading
    {
      "browser.tabs.unloadOnLowMemory" = true;
      "browser.tabs.fadeOutUnloadedTabs" = true;
      "browser.tabs.fadeOutExplicitlyUnloadedTabs" = true;
      "browser.sessionstore.restore_pinned_tabs_on_demand" = true; # Only load pinned tabs if they're focused
      "zen.tab-unloader.enabled" = true;
      "zen.tab-unloader.timeout-minutes" = 30;
      "zen.tab-unloader.excluded-urls" = lib.concatStringsSep "," [
        "mail.google.com"
        "calendar.google.com"
      ];
    }

    # Misc
    {
      "zen.theme.accent-color" = "#FB8C00";
      "middlemouse.paste" = false; # Disable middle-mouse to paste, as it causes issues in apps that use the middle mouse button to navigate
      "toolkit.legacyUserProfileCustomizations.stylesheets" = true; # Allows usage of custom CSS / userChrome.css
      "extensions.autoDisableScopes" = 0; # Automatically enable extensions pulled from nix

      # Make smooth scrolling more responsive
      "general.smoothScroll.msdPhysics.enabled" = false;
      "general.smoothScroll.mouseWheel" = true;
      "general.smoothScroll.mouseWheel.durationMinMS" = 80;
      "general.smoothScroll.mouseWheel.durationMaxMS" = 100;

      # Enable settings configs through JSON - needed for extensions.settings
      "extensions.webextensions.ExtensionStorageIDB.enabled" = false;

      "browser.ctrlTab.sortByRecentlyUsed" = true;
      "dom.webgpu.enabled" = true; # Enable WebGPU
    }

    # Zen mods
    {
      "uc.private-browsing-top-bar.border-style" = "default";
      "uc.private-browsing-top-bar.color" = "default";
      "uc.private-browsing-top-bar.highlighting-style" = "gradient";

      "theme.better_find_bar.transparent_background" = false;
    }
  ]; #endregion

  #region Search
  search =
    let
      hideEngines = engineIds: lib.attrsets.genAttrs engineIds (name: { metaData.hidden = true; });
    in
    {
      force = true;
      default = "Unduck";
      privateDefault = "Unduck";
      order = [ "Unduck" "ddg" ];

      engines = {
        # TODO: Figure out localstorage additions for custom bangs
        "Unduckify" = {
          urls = [{ template = "https://s.dunkirk.sh?q={searchTerms}"; }];
          icon = "https://s.dunkirk.sh/goose.gif";
        };

        "Nix Home-manager Options" = {
          definedAliases = [ "@hm" "@hmo" ];
          urls = [{ template = "https://home-manager-options.extranix.com/?query={searchTerms}"; }];
          icon = "https://home-manager-options.extranix.com/images/favicon.png";
        };
      }
      # Disable defaults
      // hideEngines [
        "bing"
        "google"
        "ebay"
        "ebay-pl"
        "wikipedia"
      ];
    }; #endregion

  #region Extensions
  # TODO: Add extension settings (extensions.settings) https://github.com/nix-community/home-manager/blob/0c0b0ac8af6ca76b1fcb514483a9bd73c18f1e8c/modules/programs/firefox/mkFirefoxModule.nix#L717-L763
  extensions.packages =
    (with pkgs.nur.repos.rycee.firefox-addons; [
      onepassword-password-manager
      darkreader # TODO: Link config
      duckduckgo-privacy-essentials

      ublock-origin
    ])
    ++ (with pkgs.nur.repos.mio; [
      unhook-firefox
    ]);
  #endregion

  #region userChrome
  userChrome =
    /* 
      TODO: Add zen mods as custom options? + Include mod preferences from above
      NOTE: Putting mods here seems to make properties not work 
      - so they have to be symlinked into the `~/.zen/<profile>/chrome/zen-themes/` directory 
      and their chrome.css needs to be copied into `~/.zen/<profile>/chrome/zen-themes.css` 
      */
    ''
      /*** Theme colors generated by matugen ***/
      @import url("file://${config.home.homeDirectory}/.config/dms/zen.css");

      /*** Zen mods generated via nix ***/
      ${(lib.concatStringsSep "\n" (map (mod: ''@import url("file://${mod}");'')
        [
          # "${pkgs.fetchFromGitHub {
          #   owner="RobotoSkunk";
          #   repo="zen-better-findbar";
          #   rev="20cc173c11e2e0ff74d14f6ce57097912ac0598e";
          #   sha256 = "1c23yhbykds0dwmmx961ah6755c1vrvgnb0p4mr20fwhab1s24xw";
          # }}/chrome.css"

          "${pkgs.fetchFromGitHub {
            owner="xXMacMillanXx";
            repo="remove-tab-x";
            rev="d5f77b0fff5c8c29287e9968e2bddadd60046631";
            sha256 = "1w46nf2dkmhk4kxwipfij67sqfb7i3n3a083y2h8kkcm189xg2zn";
          }}/chrome.css"

          "${pkgs.fetchFromGitHub {
            owner="danm36";
            repo="zen-browser-private-browsing-toolbar-highlighting";
            rev="ed279c179696ff6d19b01986917ec47cb83a00c7";
            sha256 = "06cg25qf08y7g1knj6jg8rpnabrzndd68ppi2gis4ppgaaar50mj";
          }}/chrome.css"
        ]
      ))}
    
    ''
    +
    builtins.readFile
      (pkgs.replaceVars ./userChrome.css {
        leafTheme = pkgs.leaf-theme-kde;
      });
  #endregion
}
