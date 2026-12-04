{
  pkgs,
  lib,
  config,
  ...
}:
let
  mkMenu =
    menu:
    let
      configFile = pkgs.writeText "config.yaml" (
        lib.generators.toYAML { } {
          anchor = "center";
          background = "#000000";
          color = "#13f507";
          border = "#13f507";
          separator = " - ";
          border_width = 2;
          corner_r = 15;
          padding = 15;
          rows_per_column = 5;
          inherit menu;
        }
      );
    in
    pkgs.writeShellScriptBin "my-menu" ''
      exec ${lib.getExe pkgs.wlr-which-key} ${configFile}
    '';
in
{
  wayland.windowManager.river.settings.map.normal = [
    (
      "Super D spawn "
      + lib.getExe (mkMenu [
        {
          key = "g";
          desc = "Gaming (Lutris)";
          cmd = "lutris";
        }
        {
          key = "o";
          desc = "Libreoffice";
          cmd = "libreoffice";
        }
        {
          key = "t";
          desc = "Terminal (tmux)";
          cmd = "foot tmux new-session -A -s main";
        }
        {
          key = "m";
          desc = "Matrix (Iamb)";
          cmd = "foot -e iamb";
        }
      ])
    )
    (
      "Super S spawn "
      + lib.getExe (mkMenu [
        {
          key = "d";
          desc = "Shutdown";
          cmd = "systemctl poweroff";
        }
        {
          key = "r";
          desc = "Reboot";
          cmd = "systemctl reboot";
        }
        {
          key = "s";
          desc = "Suspend";
          cmd = "systemctl suspend";
        }
        {
          key = "h";
          desc = "Hibernate";
          cmd = "systemctl hibernate";
        }
        {
          key = "t";
          desc = "Bottom";
          cmd = "foot -e btm";
        }
        {
          key = "v";
          desc = "Volume";
          cmd = "foot pulsemixer";
        }
      ])
    )
    (
      "Super M spawn "
      + lib.getExe (mkMenu [
        {
          key = "t";
          desc = "Terminal Mode";
          cmd = "bash ${config.home.homeDirectory}/nix/assets/scripts/terminal.sh";
        }
        {
          key = "v";
          desc = "Volume";
          cmd = "foot pulsemixer";
        }
      ])
    )
    (
      "Super G spawn "
      + lib.getExe (mkMenu [
        {
          key = "f";
          desc = "Factorio";
          cmd = "lutris lutris:rungameid/4";
        }
      ])
    )
    (
      "Super N spawn "
      + lib.getExe (mkMenu [
        {
          key = "t";
          desc = "Test";
          cmd = "foot -e nix flake check ${config.home.homeDirectory}/nixos";
        }
        {
          key = "r";
          desc = "Rebuild";
          cmd = "foot -e bash -c 'nh os switch ${config.home.homeDirectory}/nixos -H s145 && nh home switch ${config.home.homeDirectory}/nixos -c parrvx@s145'";
        }
        {
          key = "c";
          desc = "Clean";
          cmd = "foot -e bash -c 'rm -rf ${config.home.homeDirectory}/.local/share/Trash/files/* ${config.home.homeDirectory}/.local/share/Trash/info/* && nh clean all'";
        }
      ])
    )
  ];
}
