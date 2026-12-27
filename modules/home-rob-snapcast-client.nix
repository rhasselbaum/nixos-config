# Shared Snapcast client configs
{ config, pkgs, lib, ... }:
with lib;
let
  cfg = config.programs.snapcast-caprica;
in
{
  options.programs.snapcast-caprica = {
    enable = mkEnableOption "Snapcast Caprica client";
    player = mkOption {
      default = "alsa";
      type = types.enum [ "alsa" "pulse" "pipewire" "file" ];
      description = ''
        Audio playback backend.
      '';
    };
    soundcard = mkOption {
      default = "";
      type = types.str;
      description = ''
        Sound device for output.
      '';
    };
    alwaysOn = mkOption {
      default = false;
      type = types.bool;
      description = ''
        Keep the client running whenever its dependencies are up, instead of
        starting it on demand with a time limit.
      '';
    };
    latency = mkOption {
      default = 0;
      type = types.int;
      description = ''
        Device latency in milliseconds.
      '';
    };
  };

  config = mkIf cfg.enable {
    systemd.user = {
      services.snapcast-caprica = {
        Unit = {
          Description = "Snapcast client of Caprica";
          Requires = [ "pipewire.service" ];
          After = [ "pipewire.service" ];
        };
        Service = {
          Type = "exec";
          Restart = if cfg.alwaysOn then "always" else "no";
          RestartSec = mkIf cfg.alwaysOn 5;
          ExecStart = ''
            ${optionalString (!cfg.alwaysOn) "${pkgs.coreutils}/bin/timeout --preserve-status 250m "}${pkgs.snapcast}/bin/snapclient --player ${cfg.player} -h caprica.hasselbaum.net -p 1704${if cfg.soundcard != "" then " -s ${cfg.soundcard}" else ""}${if cfg.latency != 0 then " --latency ${builtins.toString cfg.latency}" else ""}
          '';
        };
        Install = mkIf cfg.alwaysOn {
          WantedBy = [ "default.target" "pipewire.service" ];
        };
      };
    };
  };
}
