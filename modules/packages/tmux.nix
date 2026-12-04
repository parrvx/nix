# Tmux configuration managed using Nix
{
  pkgs,
  lib ? pkgs.lib,
  ...
}:
let
  # 1. Tmux configuration generated in the Nix Store
  tmuxConf = pkgs.writeText "tmux.conf" ''
    set -g default-shell ${pkgs.bashInteractive}/bin/bash
    set -g default-terminal "xterm-256color"
    set -ga terminal-overrides ",xterm-256color:Tc"
    set -g status-position top
    set -g status-style "bg=#000000,fg=#13f507"
    set -g status-left " #[bold]#[fg=#13f507]  "
    set -g status-right "#[fg=#ffffff]%H:%M #[fg=#13f507] "
    set -g window-status-format " #I:#W "
    set -g window-status-style "fg=#555555"
    set -g window-status-current-format " #[bold]#I:#W* "
    set -g window-status-current-style "bg=#13f507,fg=#000000"
    set -g pane-border-style "fg=#1c1b22"
    set -g pane-active-border-style "fg=#13f507"
    set -g mouse on
    set -g mode-keys vi
    set -g base-index 1
    set -s escape-time 0
    set -g clock-mode-style 24
  '';

  # 2. Wrapper injecting the generated config file
  tmuxWithConfig = pkgs.symlinkJoin {
    name = "tmux-configured";
    paths = [ pkgs.tmux ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/tmux \
        --add-flags "-f ${tmuxConf}"
    '';
  };
in
tmuxWithConfig.overrideAttrs (oa: {
  meta = (oa.meta or { }) // {
    description = "Customized Tmux terminal multiplexer";
    mainProgram = "tmux";
  };
})
