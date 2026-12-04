{...}: {
  perSystem = {
    pkgs,
    lib,
    ...
  }: let
    # Build WeeChat with desired plugins and scripts baked in
    customWeechat = pkgs.weechat.override {
      configure = {availablePlugins, ...}: {
        plugins = with availablePlugins; [
          python
          lua
        ];
        scripts = with pkgs.weechatScripts; [
          weechat-autosort
          highmon
          multiline
        ];
      };
    };

    # Initial IRC server and UI commands executed on startup
    startupCommands = lib.concatStringsSep ";" [
      "/server add libera irc.libera.chat/6697 -tls"
      "/set irc.server.libera.nicks \"parrvx\""
      "/set irc.server.libera.username \"parrvx\""
      "/set irc.server.libera.realname \"parrvx\""
      "/set irc.server.libera.autojoin \"#nixos\""
      "/set irc.server.libera.autoconnect on"
      "/set weechat.look.mouse on"
    ];
  in {
    packages.myweechat = pkgs.symlinkJoin {
      name = "myweechat";

      paths = [customWeechat];
      buildInputs = [pkgs.makeWrapper];

      postBuild = ''
        wrapProgram $out/bin/weechat \
          --add-flags "--run-command '${startupCommands}'"
      '';

      meta = {
        mainProgram = "weechat";
      };
    };
  };
}
