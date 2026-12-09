{ pkgs, myPkgs, ... }:
{
  imports = [
    ../home/wm/river/system.nix
    ./pentest.nix
    ./fpv.nix
    ./autologin.nix
  ];

  nixpkgs.config.allowUnfree = true;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  environment.systemPackages = with pkgs; [
    libnotify
    nh
    myPkgs.mytmux
  ];
}
