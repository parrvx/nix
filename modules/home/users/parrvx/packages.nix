{ pkgs, myPkgs, ... }:
{
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    chromium
  ];
}
