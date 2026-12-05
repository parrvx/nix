{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  programs.river-classic.enable = true;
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

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  environment.systemPackages = with pkgs; [
    pulsemixer
    brightnessctl
    playerctl
    grim
    slurp
    wl-clipboard
    libnotify
    nh
  ];
}
