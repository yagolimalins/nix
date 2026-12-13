# Package group: js.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
in
{
  config = lib.mkIf (on "js") {
    home.packages = with pkgs; [
      typescript
      nodejs
      deno
      tsx
      tailwindcss_4
      prisma
    ];

    # Prisma 7 CLI wraps schema-engine; export for project-local `npx prisma` too.
    home.sessionVariables = {
      PRISMA_SCHEMA_ENGINE_BINARY = "${pkgs.prisma-engines}/bin/schema-engine";
    };
  };
}
