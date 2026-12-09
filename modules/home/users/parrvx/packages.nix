{ pkgs, myPkgs, ... }:
{
  home.packages =
    (builtins.attrValues myPkgs)
    ++ (with pkgs; [
      iamb
      chromium
      firefox
      btop
    ]);
}
