{ pkgs, ... }:

{
  services.swayidle = {
    enable = true;

    systemdTargets = [ "niri.service" ];

    # Keep monitoring idle time while hyprlock is running.
    extraArgs = [];

    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.hyprlock}/bin/hyprlock";
      }
      {
        timeout = 600;
        command = "${pkgs.niri}/bin/niri msg action power-off-monitors";
      }
    ];
  };
}
