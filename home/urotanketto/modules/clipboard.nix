{ ... }:

{
  services.cliphist = {
    enable = true;
    systemdTargets = [ "niri.service" ];
  };

  home.file.".local/bin/cliphist-wofi" = {
    text = ''
      #!/usr/bin/env bash
      set -euo pipefail

      # Pick an entry, decode it, and put it back to clipboard
      sel="$(cliphist list | wofi --dmenu --prompt 'clipboard')"
      [ -z "''${sel:-}" ] && exit 0

      cliphist decode <<<"$sel" | wl-copy
    '';
    executable = true;
  };

  xdg.desktopEntries.cliphist = {
    name = "Clipboard History";
    comment = "Select from clipboard history";
    exec = "/home/urotanketto/.local/bin/cliphist-wofi";
    terminal = false;
    categories = [ "Utility" ];
  };
}
