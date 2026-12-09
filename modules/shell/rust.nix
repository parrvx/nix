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
      # Toolchain essencial do Rust
      rustc
      cargo
      rust-analyzer
      clippy
      rustfmt

      # Ferramentas recomendadas para aprendizado e produtividade
      rustlings
      cargo-watch

      # Dependências comuns de compilação em sistemas Linux
      pkg-config
      openssl
    ]);

  # Garante que o rust-analyzer encontre o código-fonte da biblioteca padrão
  RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";

  shellHook = ''
    ${old.shellHook or ""}
    echo "-> Complemento Rust ativo! ($(rustc --version))"
  '';
})
