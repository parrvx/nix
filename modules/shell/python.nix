{
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  baseShell = import ./default.nix { inherit pkgs; };
in
baseShell.overrideAttrs (old: {
  nativeBuildInputs =
    (old.nativeBuildInputs or [ ])
    ++ (with pkgs; [
      typst
      (python3.withPackages (
        ps: with ps; [
          polars
          duckdb
        ]
      ))
    ]);

  shellHook = ''
    ${old.shellHook}
    echo "-> Complemento Python & Typst ativo!"
  '';
})
