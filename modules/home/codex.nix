{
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
}
