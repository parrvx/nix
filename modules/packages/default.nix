# packages/default.nix
{ pkgs }:
{
  myhelix = pkgs.callPackage ./helix.nix { };
  mytmux = pkgs.callPackage ./tmux.nix { };
  # myyazi = pkgs.callPackage ./yazi.nix { };
}
