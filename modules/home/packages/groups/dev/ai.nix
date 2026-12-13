# Package group: ai.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;

  # nixpkgs ships cursor-agent; upstream CLI entrypoint is also named agent.
  cursorAgentCli = pkgs.symlinkJoin {
    name = "cursor-agent-cli";
    paths = [ pkgs.cursor-cli ];
    postBuild = "ln -s cursor-agent $out/bin/agent";
  };
in
{
  config = lib.mkIf (on "ai") {
    home.packages = [
      pkgs.claude-code
      cursorAgentCli
    ];
  };
}
