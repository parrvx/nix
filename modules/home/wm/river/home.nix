{ ... }:
{
  imports = [
    ./river.nix
    ./fuzzel.nix
    ./wlr.nix
    ./mako.nix
    ./foot.nix
  ];

  programs.bottom = {
    enable = true;
    settings = {
      flags = {
        battery = true;
      };
    };
  };
}
