{ ... }:
{
  # Autologin nativo no tty1 sem Display Manager
  services.getty.autologinUser = "parrvx";

  # Inicia o River automaticamente apenas ao logar no tty1 (mantém tty2..tty6 livres como fallback)
  programs.bash.loginShellInit = ''
    if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
      exec river
    fi
  '';
}
