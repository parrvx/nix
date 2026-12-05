{
  pkgs ? import <nixpkgs> { },
  myPkgs ? { },
}:
pkgs.mkShell {
  # Pacotes disponíveis apenas dentro do nix develop
  packages =
    (builtins.attrValues myPkgs)
    ++ (with pkgs; [
      nixfmt
      curl
      yazi
      lazygit
      carapace
      zoxide
      fzf
      typst
      (python3.withPackages (
        ps: with ps; [
          polars
          duckdb
        ]
      ))
    ]);

  # Inicialização do shell (substitui programs.bash e integrações do Home Manager)
  shellHook = ''
    export EDITOR="hx"
    export VISUAL="hx"
    export NH_FLAKE="$HOME/nix"
    export FLAKE="$HOME/nix"
    # Aliases
    alias l="ls -la"
    alias lg="lazygit"
    alias ..="cd .."
    alias ...="cd ../.."
    alias rb="nh os switch ~/nix -H s145 && nh home switch ~/nix -c parrvx@s145"
    alias nfmt="cd ~/nix && nix fmt && nix flake check && git add ."
    alias z="zoxide"

    # Função yazi (y)
    function y() {
      local tmp cwd
      tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
      command yazi "$@" --cwd-file="$tmp"
      IFS= read -r -d "" cwd < "$tmp"
      [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
      command rm -f -- "$tmp"
    }

    # Integrações que o Home Manager fazia automaticamente
    eval "$(zoxide init bash)"
    eval "$(carapace _carapace bash)"
    eval "$(fzf --bash)"

    echo "Ambiente de desenvolvimento Nix carregado!"
  '';
}
