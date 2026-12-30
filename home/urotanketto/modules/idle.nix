{ pkgs, ... }:

let
  lock = "${pkgs.swaylock}/bin/swaylock -f";
in
{
  programs.swaylock = {
    enable = true;

    settings = {
      color = "161821";
    };
  };

  services.swayidle = {
    enable = true;

    systemdTargets = [ "niri.service" ];

    events = {
      before-sleep = lock;
    };

    timeouts = [
      {
        timeout = 300;
        command = lock;
      }
      {
        timeout = 600;
        command = "${pkgs.niri}/bin/niri msg action power-off-monitors";
      }
    ];
  };
}
