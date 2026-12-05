{ pkgs, myPkgs, ... }:
{
  imports = [
    ../../wm/river
  ];
  home.username = "parrvx";
  home.homeDirectory = "/home/parrvx";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    chromium
  ];

  programs.git = {
    enable = true;
    settings.user.name = "parrvx";
    settings.user.email = "parrvx@gmail.com";
  };
}
