# Zen search engines + aliases + policies/profile shell.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.zen;
  icons = import ./icons.nix { inherit pkgs; };
  inherit (icons)
    chatgptIcon
    geminiIcon
    imagesIcon
    mapsIcon
    youtubeIcon
    githubIcon
    nixIcon
    wikipediaIcon
    ;
in
{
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
      };
    };
  };
}
