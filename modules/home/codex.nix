{
  config,
  lib,
  ...
}: {
  programs.codex = {
    enable = true;
    mutableSettings = true;

    settings = {
      approvals_reviewer = "auto_review";
      cli_auth_credentials_store = "keyring";
      service_tier = "default";
      web_search = "indexed";

      features = {
        memories = true;
        prevent_idle_sleep = true;
      };

      mcp_servers.atuin = {
        command = "atuin";
        args = [ "mcp" ];
      };
      memories.dedicated_tools = true;
      notice.hide_rate_limit_model_nudge = true;

      tui = {
        keymap.chat.interrupt_turn = "ctrl-[";
        notification_method = "osc777";
        status_line = [
          "model-with-reasoning"
          "five-hour-limit"
          "weekly-limit"
          "context-remaining"
          "current-dir"
        ];
        theme = "catppuccin-mocha";
      };
    };
  };

  home.activation.atuinCodexHooks = lib.hm.dag.entryAfter [ "codexMutableSettings" ] ''
    # Atuin resolves the hook command from PATH. Keep it valid across upgrades.
    run env PATH="${config.home.profileDirectory}/bin:$PATH" atuin setup --only --agent-history --agents codex
  '';

  systemd.user.services.codex-daemon = let
    codex = lib.getExe config.programs.codex.package;
  in {
    Unit = {
      Description = "Start the Codex app-server daemon after session unlock";
      PartOf = [ "session-unlocked.target" ];
    };
    Service = {
      ExecStartPre = "${codex} app-server daemon enable-remote-control";
      ExecStart = "${codex} app-server daemon start";
      ExecStop = "${codex} app-server daemon stop";
      RemainAfterExit = true;
      Type = "oneshot";
    };
    Install.WantedBy = [ "session-unlocked.target" ];
  };
}
