{ pkgs, ... }:
{
  imports = [
    ../home/wm/river/system.nix
  ];

  nixpkgs.config.allowUnfree = true;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableBashIntegration = true;
  };

  environment.systemPackages = with pkgs; [
    libnotify
    nh
    bottom
  ];
}
