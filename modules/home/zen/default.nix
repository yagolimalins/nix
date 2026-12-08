#
# zen — Home Manager profile (community flake programs.zen-browser)
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.zen;

  # Local PNGs via Google's favicon service — same origin for every engine.
  # `name` is required: query-string URLs would put `?` in the store path and
  # break file:// icons in search.json.
  searchEngineIcon =
    domain: sha256:
    pkgs.fetchurl {
      inherit sha256;
      url = "https://www.google.com/s2/favicons?domain=${domain}&sz=64";
      name = "${domain}-favicon.png";
    };

  chatgptIcon = searchEngineIcon "chatgpt.com" "0xmjw4qdgz68rkw42l3az879x65hqwhbp9bl1ydilw5sjcpxgf2g";
  geminiIcon = searchEngineIcon "gemini.google.com" "1askw343wfykbxj6m4mfnmn5ay68xx2zj9kcs6dqh19ppy4b3pb9";
  imagesIcon = searchEngineIcon "images.google.com" "0104lb3i93a4pivhmwibpzyj6jnyl2w0547lbfd14dfdmz9d1i53";
  mapsIcon = searchEngineIcon "maps.google.com" "0098l163rd1pb9sbhidczhqdbhz19r5l5s67j9d9dc5nlqk26wkv";
  youtubeIcon = searchEngineIcon "youtube.com" "0mgvrqi5xiyx29yzpvibja0nylcznb5gmlm8gdd4wwhgx47plwpl";
  githubIcon = searchEngineIcon "github.com" "01lfjscn21bn04all0gy66hvvnvrwr8hjvx1m6lf1vx8y3xzp08s";
  nixIcon = searchEngineIcon "search.nixos.org" "1v1k4b4nv3dfcbd2h60hdm20p37qwy4xi1af8wdivw91qh376ahx";
  wikipediaIcon = searchEngineIcon "wikipedia.org" "0m2vy77y12yrakxk025hn8rjn1xinpjcb2zb94g7nzla15nhdcr2";
in
{
  options.${namespace}.zen.enable = lib.mkEnableOption "Zen Browser with collapsed sidebar by default";

  config = lib.mkIf cfg.enable {
    programs.zen-browser = {
      enable = true;

      policies = {
        DisablePocket = true;
        DontCheckDefaultBrowser = true;
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        PasswordManagerEnabled = false;
      };

      profiles.default = {
        id = 0;
        name = "default";
        isDefault = true;

        search = {
          force = true;
          default = "google";
          privateDefault = "google";
          # Web → images/maps → AI search → AI chat → media → code → docs.
          order = [
            "google"
            "img"
            "map"
            "perplexity"
            "chatgpt"
            "gemini"
            "youtube"
            "github"
            "nix"
            "wikipedia"
          ];
          engines = {
            # Config engines ignore same-id custom defs; only metaData sticks.
            google.metaData.alias = "@ggl";
            # Hidden from the picker; aliases reserved so nothing else claims them.
            bing.metaData = {
              hidden = true;
              alias = "@bin";
            };
            ddg.metaData = {
              hidden = true;
              alias = "@ddg";
            };
            img = {
              name = "Google Images";
              urls = [
                {
                  template = "https://www.google.com/search";
                  params = [
                    {
                      name = "tbm";
                      value = "isch";
                    }
                    {
                      name = "q";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
              icon = imagesIcon;
              definedAliases = [ "@img" ];
            };
            map = {
              name = "Google Maps";
              urls = [
                {
                  template = "https://www.google.com/maps/search/{searchTerms}";
                }
              ];
              icon = mapsIcon;
              definedAliases = [ "@map" ];
            };
            chatgpt = {
              name = "ChatGPT";
              urls = [
                {
                  template = "https://chatgpt.com/?q={searchTerms}&hints=search&ref=ext";
                }
              ];
              icon = chatgptIcon;
              definedAliases = [ "@gpt" ];
            };
            # Gemini ignores ?q= unless a userscript/extension fills the prompt.
            gemini = {
              name = "Gemini";
              urls = [
                {
                  template = "https://gemini.google.com/app?q={searchTerms}";
                }
              ];
              icon = geminiIcon;
              definedAliases = [ "@gem" ];
            };
            # Built-in config engine — only metaData applies (alias, not definedAliases).
            perplexity.metaData.alias = "@ppx";
            youtube = {
              name = "YouTube";
              urls = [
                {
                  template = "https://www.youtube.com/results";
                  params = [
                    {
                      name = "search_query";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
              icon = youtubeIcon;
              definedAliases = [ "@ytb" ];
            };
            github = {
              name = "GitHub";
              urls = [
                {
                  template = "https://github.com/search";
                  params = [
                    {
                      name = "q";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
              icon = githubIcon;
              definedAliases = [ "@git" ];
            };
            nix = {
              name = "NixOS Search";
              urls = [
                {
                  template = "https://search.nixos.org/packages";
                  params = [
                    {
                      name = "query";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
              icon = nixIcon;
              definedAliases = [ "@nix" ];
            };
            # Replaces the built-in Wikipedia engine (same key).
            wikipedia = {
              name = "Wikipedia";
              urls = [
                {
                  template = "https://en.wikipedia.org/wiki/Special:Search";
                  params = [
                    {
                      name = "search";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
              icon = wikipediaIcon;
              definedAliases = [ "@wik" ];
            };
          };
        };

        settings = {
          # Collapsed Toolbar: icon sidebar (not Single Toolbar / expanded).
          "zen.view.sidebar-expanded" = false;
          "zen.view.use-single-toolbar" = false;

          # Keep Google/etc. logins across restarts (same fix as LibreWolf).
          "privacy.sanitize.sanitizeOnShutdown" = false;
          "privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
          # No form history of any kind.
          "privacy.clearOnShutdown_v2.formdata" = true;

          # Settings → Privacy: "Tell websites not to sell or share my data" (GPC).
          "privacy.globalprivacycontrol.enabled" = true;
          "privacy.globalprivacycontrol.pbmode.enabled" = true;
          "privacy.globalprivacycontrol.functionality.enabled" = true;

          # Disable Firefox Translations (no offer to translate pages).
          "browser.translations.enable" = false;
          "browser.translations.automaticallyPopup" = false;
          "browser.formfill.enable" = false;
          "extensions.formautofill.addresses.enabled" = false;
          "extensions.formautofill.creditCards.enabled" = false;
          "signon.rememberSignons" = false;

          # Always save downloads to ~/Downloads (no ask-where dialog).
          "browser.download.useDownloadDir" = true;
          "browser.download.folderList" = 2;
          "browser.download.dir" = "${config.home.homeDirectory}/Downloads";

          # Restore previous windows and tabs on startup.
          "browser.startup.page" = 3;
          "browser.sessionstore.privacy_level" = 0;

          # New tabs at the bottom of the sidebar.
          # Zen's own layout pref (not just Firefox insertAfter*): default true = top.
          "zen.view.show-newtab-button-top" = false;
          "browser.tabs.insertAfterCurrent" = false;
          "browser.tabs.insertRelatedAfterCurrent" = false;

          # Ctrl+Tab in visual sidebar order (not MRU).
          "browser.ctrlTab.sortByRecentlyUsed" = false;

          # Tokyo Night Storm + Inter (mirror LibreWolf).
          "ui.systemUsesDarkTheme" = 1;
          "browser.theme.content.theme" = 0;
          "browser.theme.toolbar-theme" = 0;
          "layout.css.prefers-color-scheme.content-override" = 2;
          "font.name.sans-serif.x-western" = "Inter";
          "font.name.sans-serif.x-unicode" = "Inter";

          "browser.urlbar.placeholderName" = "Google";
          "browser.urlbar.placeholderName.private" = "Google";

          # Hide search-engine icon row in the urlbar (Ctrl+T); @aliases still work.
          "zen.urlbar.hide-one-offs" = true;
        };
      };
    };

    # Package ships "Zen Browser (Beta)"; drop the channel suffix in the launcher.
    xdg.desktopEntries."zen-beta" = {
      name = "Zen Browser";
      genericName = "Web Browser";
      exec = "zen-beta --name zen-beta %U";
      icon = "zen-browser";
      terminal = false;
      categories = [
        "Network"
        "WebBrowser"
      ];
      mimeType = [
        "text/html"
        "text/xml"
        "application/xhtml+xml"
        "application/vnd.mozilla.xul+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      startupNotify = true;
      settings.StartupWMClass = "zen-beta";
      actions = {
        new-private-window = {
          name = "New Private Window";
          exec = "zen-beta --private-window %U";
        };
        new-window = {
          name = "New Window";
          exec = "zen-beta --new-window %U";
        };
        profile-manager-window = {
          name = "Profile Manager";
          exec = "zen-beta --ProfileManager";
        };
      };
    };
  };
}
