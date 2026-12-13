# Helix languages — LSP, DAP, formatters, extraPackages.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.helix;
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;

  lldbDap = "${pkgs.lldb}/bin/lldb-dap";

  # Merged with Helix built-in languages.toml — debugger override only; format via rust-analyzer.
  rustLanguage = {
    name = "rust";
    "auto-format" = true;
    debugger = {
      name = "lldb-dap";
      transport = "stdio";
      command = lldbDap;
      templates = [
        {
          name = "binary";
          request = "launch";
          completion = [
            {
              name = "binary";
              completion = "filename";
            }
          ];
          args.program = "{0}";
        }
        {
          name = "binary (terminal)";
          request = "launch";
          completion = [
            {
              name = "binary";
              completion = "filename";
            }
          ];
          args = {
            program = "{0}";
            runInTerminal = true;
          };
        }
        {
          name = "attach";
          request = "attach";
          completion = [ "pid" ];
          args.pid = "{0}";
        }
      ];
    };
  };

  # Same clippy check as Zed (modules/home/packages/groups/dev/ides.nix).
  rustAnalyzerConfig = {
    check = {
      command = "clippy";
    };
  };

  # Helix defines tailwindcss-ls but does not attach it to web languages.
  withTailwind = name: servers: {
    inherit name;
    language-servers = servers ++ [ "tailwindcss-ls" ];
  };

  # Helix ships js-debug-dap for javascript with an empty command; typescript
  # has no debugger at all. vscode-js-debug's `js-debug` wrapper is the server.
  jsDebugger = {
    name = "js-debug-dap";
    transport = "tcp";
    command = lib.getExe pkgs.vscode-js-debug;
    "port-arg" = "{} 127.0.0.1";
    quirks.absolute-paths = true;
    templates = [
      {
        name = "source";
        request = "launch";
        completion = [
          {
            name = "main";
            completion = "filename";
            default = "index.js";
          }
        ];
        args = {
          program = "{0}";
          skipFiles = [ "<node_internals>/**" ];
        };
      }
      {
        name = "source (deno)";
        request = "launch";
        completion = [
          {
            name = "main";
            completion = "filename";
            default = "main.ts";
          }
        ];
        args = {
          program = "{0}";
          runtimeExecutable = "deno";
          runtimeArgs = [
            "run"
            "--inspect-wait"
            "--allow-all"
          ];
          attachSimplePort = "9229";
          skipFiles = [ "<node_internals>/**" ];
        };
      }
      {
        name = "attach";
        request = "attach";
        completion = [ "pid" ];
        args = {
          mode = "local";
          processId = "{0}";
        };
      }
    ];
  };

  # deno lsp for deno.json; tsserver for Node. Both attached, gated by roots.
  jsTsLanguage = name: ext: {
    inherit name;
    roots = [
      "deno.json"
      "deno.jsonc"
      "package.json"
      "tsconfig.json"
    ];
    # Both listed; required-root-patterns start only one per project.
    language-servers = [
      "typescript-language-server"
      "deno"
      "tailwindcss-ls"
    ];
    "auto-format" = true;
    formatter = {
      command = "deno";
      args = [
        "fmt"
        "-"
        "--ext"
        ext
      ];
    };
    debugger = jsDebugger;
  };

  jsLanguages = [
    (withTailwind "html" [ "vscode-html-language-server" ])
    (withTailwind "css" [ "vscode-css-language-server" ])
    (jsTsLanguage "javascript" "js")
    (jsTsLanguage "typescript" "ts")
    (jsTsLanguage "jsx" "jsx")
    (jsTsLanguage "tsx" "tsx")
  ];

  # Full server tables — Helix does not merge `command` from the built-in
  # languages.toml when the user file redefines the same server name.
  jsLanguageServers = {
    deno = {
      command = "deno";
      args = [ "lsp" ];
      config.deno.enable = true;
      required-root-patterns = [
        "deno.json"
        "deno.jsonc"
      ];
    };
    typescript-language-server = {
      command = lib.getExe pkgs.typescript-language-server;
      args = [ "--stdio" ];
      config = {
        hostInfo = "helix";
        # Workspace has no node_modules/typescript; pin the nixpkgs tsserver.
        tsserver.path = "${pkgs.typescript}/lib/node_modules/typescript/lib/tsserver.js";
      };
      required-root-patterns = [ "package.json" ];
    };
  };

  helixExtraPackages =
    lib.optionals (on "rust") [ pkgs.lldb ]
    ++ lib.optionals (on "c") [ pkgs.clang-tools ]
    ++ lib.optionals (on "python") [
      pkgs.ty
      pkgs.ruff
    ]
    ++ lib.optionals (on "js") [
      pkgs.typescript
      pkgs.typescript-language-server
      pkgs.vscode-langservers-extracted
      pkgs.tailwindcss-language-server
      pkgs.taplo
      pkgs.prisma-language-server
      pkgs.vscode-js-debug
    ]
    ++ lib.optionals (on "jvm") [ pkgs.jdt-language-server ]
    ++ lib.optionals (on "dotnet") [
      pkgs.omnisharp-roslyn
      pkgs.netcoredbg
    ]
    ++ [
      pkgs.marksman
      pkgs.bash-language-server
      pkgs.yaml-language-server
    ];
in
{
  config = lib.mkIf (cfg.enable && on "editors") {
    programs.helix = {
      enable = true;
      defaultEditor = false;
      extraPackages = helixExtraPackages;
      languages = {
        language = lib.optionals (on "rust") [ rustLanguage ] ++ lib.optionals (on "js") jsLanguages;
        language-server =
          lib.optionalAttrs (on "rust") {
            rust-analyzer.config = rustAnalyzerConfig;
          }
          // lib.optionalAttrs (on "js") jsLanguageServers;
      };
    };
  };
}
