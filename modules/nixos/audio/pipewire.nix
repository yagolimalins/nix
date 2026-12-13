# PipeWire core (ALSA/Pulse/JACK) + clock/quantum settings.
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.audio;
in
{
  config = lib.mkIf cfg.enable {
    ############################################################
    # PipeWire (replaces PulseAudio)
    ############################################################

    services.pulseaudio.enable = false;

    # pw-jack / JACK apps (e.g. REAPER) against PipeWire.
    environment.systemPackages = [ pkgs.pipewire.jack ];


    services.pipewire = {
      enable = true;
      wireplumber.enable = true;

      alsa = {
        enable = true;
        support32Bit = true;
      };

      pulse.enable = true;

      # Global Audio Engine Settings (Optimized for 44.1kHz Hardware)
      extraConfig.pipewire."10-audio-settings" = {
        "context.properties" = {
          "default.clock.rate" = 44100;
          "default.clock.allowed-rates" = [
            44100
            48000
            96000
          ];
          "default.clock.quantum" = 128;
          "default.clock.min-quantum" = 32;
          "default.clock.max-quantum" = 2048;
          "default.clock.quantum-limit" = 8192;
        };
        "context.modules" = [
          {
            name = "libpipewire-module-rt";
            args = {
              "nice.level" = -11;
              "rt.prio" = 88;
            };
            flags = [
              "ifexists"
              "nofail"
            ];
          }
        ];
        "settings" = {
          "settings.check-quantum" = true;
        };
      };

      # FIXED: Replaced extraConfig.pipewire-jack with extraConfig.jack
      extraConfig.jack."10-jack-settings" = {
        "jack.properties" = {
          "node.latency" = "128/44100";
          "node.force-quantum" = 128;
        };
      };
    };
  };
}
