{ config, pkgs, ... }:

{
  programs.steam.enable = true;

  environment.systemPackages = with pkgs; [
    espeak-ng # Necessário para narração de voz dentro do simulador
    unzip
  ];

  hardware.uinput.enable = true;
  services.udev.packages = [ pkgs.game-devices-udev-rules ];
}
