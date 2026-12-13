# Package group: rust.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.packages;
  on = lib.${namespace}.packageGroupOn cfg;

  # Binary toolchain with wasm target (nixpkgs rustc has host only).
  rustToolchain = pkgs.rust-bin.stable.latest.default.override {
    extensions = [
      "rust-src"
      "rustfmt"
      "clippy"
      "rust-analyzer"
    ];
    targets = [ "wasm32-unknown-unknown" ];
  };
in
{
  config = lib.mkIf (on "rust") {
    home.packages = with pkgs; [
      rustToolchain
      cargo-watch
      trunk
      sqlx-cli
      sea-orm-cli
      loco
      pkg-config
      openssl
      mold
      sccache
    ];

    home.sessionVariables = {
      OPENSSL_LIB_DIR = "${pkgs.openssl.out}/lib";
      OPENSSL_INCLUDE_DIR = "${pkgs.openssl.dev}/include";
      RUSTC_WRAPPER = "${pkgs.sccache}/bin/sccache";
      RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";
    };

    # rust-bin already provides cargo — only manage config.toml.
    programs.cargo = {
      enable = true;
      package = null;
      settings = {
        target."x86_64-unknown-linux-gnu".rustflags =
          [
            "-C"
            "link-arg=-fuse-ld=mold"
            "-C"
            "link-arg=-B${pkgs.mold}/bin"
          ]
          ++ lib.optionals (cfg.dioxus.enable || cfg.tauri.enable) [
            "-C"
            "link-arg=-L${pkgs.xdotool}/lib"
          ];
      };
    };
  };
}
