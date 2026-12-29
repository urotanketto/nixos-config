{ ... }:

{
  xdg.configFile."niri/config.kdl".source = 
    ../niri/config.kdl;

  # Start Waybar with the Niri session.
  xdg.configFile."systemd/user/niri.service.d/waybar.conf".text = ''
    [Unit]
    Wants=waybar.service
  '';
}

