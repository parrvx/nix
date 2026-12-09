# Tmux configuration managed using Nix
{
  pkgs,
  lib ? pkgs.lib,
  ...
}:
let
  # 1. Bash init script exclusivo para sessões dentro do mytmux
  tmuxBashRc = pkgs.writeText "tmux-bashrc" ''
    # Carrega o /etc/bashrc e ~/.bashrc do sistema se existirem
    [ -f /etc/bashrc ] && source /etc/bashrc
    [ -f ~/.bashrc ] && source ~/.bashrc

    # Tema Matrix (#13f507) e previews ricos para o FZF
    export FZF_DEFAULT_OPTS=" \
      --height 45% --layout=reverse --border rounded \
      --color=bg+:#1c1b22,bg:#000000,spinner:#13f507,hl:#13f507 \
      --color=fg:#ffffff,header:#13f507,info:#13f507,pointer:#13f507 \
      --color=marker:#13f507,fg+:#ffffff,prompt:#13f507,hl+:#13f507"

    # Busca de arquivos (Ctrl+T) usando fd + preview com bat
    export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :300 {} 2>/dev/null || cat {}'"

    # Busca de pastas (Alt+C) usando fd + preview de árvore
    export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
    export FZF_ALT_C_OPTS="--preview 'ls -la --color=always {}'"

    # Busca de histórico (Ctrl+R)
    export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:hidden:wrap --bind '?:toggle-preview'"

    # Ativa keybindings do fzf (Ctrl+R, Ctrl+T, Alt+C) e zoxide
    eval "$(fzf --bash)"
    eval "$(zoxide init bash)"

    # Atalhos úteis do dia a dia
    alias l="ls -la --color=auto"
    alias ..="cd .."
    alias ...="cd ../.."
  '';

  # 2. Script fzf para trocar sessões/janelas dentro do tmux (Prefix + s)
  tmuxSessionizer = pkgs.writeShellScriptBin "tmux-fzf-switch" ''
    TARGET=$(tmux list-windows -a -F "#{session_name}:#{window_index} - #{window_name} (#{pane_current_path})" \
      | fzf --reverse --border rounded --prompt="  Tmux Switch: " \
      | awk '{print $1}')
    if [ -n "$TARGET" ]; then
      tmux switch-client -t "$TARGET"
    fi
  '';

  # 3. Tmux configuration generated in the Nix Store
  tmuxConf = pkgs.writeText "tmux.conf" ''
    set -g default-shell ${pkgs.bashInteractive}/bin/bash
    set -g default-command "${pkgs.bashInteractive}/bin/bash --rcfile ${tmuxBashRc} -i"
    set -g default-terminal "xterm-256color"
    set -ga terminal-overrides ",xterm-256color:Tc"

    # Visual Matrix (#13f507)
    set -g status-position top
    set -g status-style "bg=#000000,fg=#13f507"
    set -g status-left " #[bold]#[fg=#13f507] #S  "
    set -g status-right "#[fg=#ffffff]%H:%M #[fg=#13f507] "
    set -g window-status-format " #I:#W "
    set -g window-status-style "fg=#555555"
    set -g window-status-current-format " #[bold]#I:#W* "
    set -g window-status-current-style "bg=#13f507,fg=#000000"
    set -g pane-border-style "fg=#1c1b22"
    set -g pane-active-border-style "fg=#13f507"

    # Usabilidade & Navegação
    set -g mouse on
    set -g mode-keys vi
    set -g base-index 1
    setw -g pane-base-index 1
    set -g renumber-windows on
    set -g history-limit 50000
    set -s escape-time 0
    set -g clock-mode-style 24

    # Splits intuitivos mantendo o diretório atual
    bind | split-window -h -c "#{pane_current_path}"
    bind - split-window -v -c "#{pane_current_path}"
    bind c new-window -c "#{pane_current_path}"

    # Navegação entre painéis estilo Vim (Prefix + h/j/k/l)
    bind h select-pane -L
    bind j select-pane -D
    bind k select-pane -U
    bind l select-pane -R

    # Seletor rápido de sessões/janelas com FZF (Prefix + f)
    bind f display-popup -E -w 70% -h 50% "${tmuxSessionizer}/bin/tmux-fzf-switch"

    # Cópia estilo Vi integrada com Wayland (wl-copy)
    bind -T copy-mode-vi v send-keys -X begin-selection
    bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy"
  '';

  # 4. Wrapper injetando o tmux.conf e as ferramentas no PATH
  tmuxWithConfig = pkgs.symlinkJoin {
    name = "tmux-configured";
    paths = [ pkgs.tmux ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/tmux \
        --add-flags "-f ${tmuxConf}" \
        --prefix PATH : ${
          lib.makeBinPath (
            with pkgs;
            [
              fzf
              fd
              bat
              ripgrep
              zoxide
              wl-clipboard
              gawk
            ]
          )
        }
    '';
  };
in
tmuxWithConfig.overrideAttrs (oa: {
  meta = (oa.meta or { }) // {
    description = "Customized Tmux terminal multiplexer with FZF integration";
    mainProgram = "tmux";
  };
})
