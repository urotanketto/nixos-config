{ pkgs, ... }:

{
  services.swayidle = {
    enable = true;

    systemdTargets = [ "niri.service" ];

    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.hyprlock}/bin/hyprlock";
      }
    ];
  };
}
