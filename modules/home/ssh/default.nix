{ pkgs, ... }: let
  confirmProduction = pkgs.writeShellScript "confirm-production" ''
    exec 2>/dev/null </dev/tty >/dev/tty 2>&1 || exit 1
    printf '\n\033[1;33;41m ⚠ 生产环境警告 ⚠ \033[0m\n登录身份: %s\n目标主机: %s\n' "$1" "$2"
    read -r -p "确认登录生产环境？输入 YES 继续: " answer && [[ "$answer" == YES ]]
  '';
in {
  home.secretFiles.".ssh/config.local" = ./config.local.tmpl;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "config.local" ];

    settings = {
      "*" = {
        ServerAliveInterval = 60;
      };

      "github.com gist.github.com" = {
        HostName = "ssh.github.com";
        Port = 443;
        User = "git";
      };

      production = {
        header = ''Match originalhost *-prod,prod-* !exec "${confirmProduction} '%r' '%h'"'';
        RefuseConnection = "\"Production login cancelled\"";
      };
    };
  };
}
