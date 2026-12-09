{
  pkgs ? import <nixpkgs> { },
  ...
}:
pkgs.mkShell {
  packages = with pkgs; [
    nixfmt
    curl
    yazi
    lazygit
    carapace
    zoxide
    fzf
  ];

  shellHook = ''
    export EDITOR="hx"
    export VISUAL="hx"
    export NH_FLAKE="$HOME/nix"
    export FLAKE="$HOME/nix"

    alias l="ls -la"
    alias lg="lazygit"
    alias ..="cd .."
    alias ...="cd ../.."
    alias rb="nh os switch ~/nix -H s145 && nh home switch ~/nix -c parrvx@s145"
    alias nfmt="cd ~/nix && nix fmt && nix flake check && git add ."
    alias z="zoxide"

    function y() {
      local tmp cwd
      tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
      command yazi "$@" --cwd-file="$tmp"
      IFS= read -r -d "" cwd < "$tmp"
      [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
      command rm -f -- "$tmp"
    }

    eval "$(zoxide init bash)"
    eval "$(carapace _carapace bash)"
    eval "$(fzf --bash)"

    echo "Ambiente de desenvolvimento Nix carregado!"
  '';
}
