{ pkgs, ... }:

let
  checkLock = pkgs.writeShellScript "check-lock" ''
    while true; do
      locked="$(${pkgs.systemd}/bin/loginctl show-session auto -p LockedHint --value)" || exit 1

      if [ "$locked" = "yes" ]; then
        echo "Lock detected"
        exit 0
      fi

      ${pkgs.coreutils}/bin/sleep 0.1
    done
  '';

  lockBeforeSleep = pkgs.writeShellScript "lock-before-sleep" ''
    locked="$(${pkgs.systemd}/bin/loginctl show-session auto -p LockedHint --value)" || exit 1

    if [ "$locked" = "yes" ]; then
      exit 0
    fi

    ${pkgs.systemd}/bin/systemd-run --user \
      --unit=hyprlock-before-sleep \
      --service-type=exec \
      --collect \
      ${pkgs.hyprlock}/bin/hyprlock --grace 0 || exit 1

    ${pkgs.coreutils}/bin/timeout 4s ${checkLock}
  '';
in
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

  systemd.user.services.lock-before-sleep = {
    Unit = {
      Description = "Lock the screen before sleeping";
      After = [ "niri.service" ];
      PartOf = [ "niri.service" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    Service = {
      Type = "simple";
      ExecStart = "${pkgs.swayidle}/bin/swayidle -w before-sleep ${lockBeforeSleep}";
      Restart = "on-failure";
    };

    Install = {
      WantedBy = [ "niri.service" ];
    };
  };

  systemd.user.services.lock-session = {
    Unit = {
      Description = "Lock the current Wayland session";
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    Service = {
      Type = "oneshot";
      ExecStart = "${lockBeforeSleep}";
    };
  };
}
