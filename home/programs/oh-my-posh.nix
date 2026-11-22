# Prompt; the fish integration is enabled by the module.
{
  programs.oh-my-posh = {
    enable = true;
    settings = {
      version = 3;
      transient_prompt = {
        foreground = "green";
        template = "# ";
      };
      blocks = [
        {
          type = "prompt";
          alignment = "left";
          newline = true;
          segments = [
            {
              type = "session";
              style = "plain";
              template = "{{ if .Root }}<red>{{ else }}<yellow>{{ end }}{{ if .SSHSession }}[r] {{ end }}{{ .UserName }}{{ if .SSHSession }} on {{ .HostName }}{{ end }}</>";
            }
            {
              type = "git";
              style = "plain";
              foreground = "green";
              template = " 󰘬 {{ .HEAD }}";
              properties = {
                branch_icon = "";
                commit_icon = "@";
                cache_duration = "none";
                fetch_status = true;
              };
            }
            {
              type = "path";
              style = "plain";
              foreground = "blue";
              template = " {{ .Path }} ";
              properties = {
                style = "fish";
                folder_separator_icon = "/";
              };
            }
          ];
        }
        {
          type = "prompt";
          alignment = "left";
          newline = true;
          segments = [
            {
              type = "text";
              style = "plain";
              foreground = "green";
              template = "# ";
            }
          ];
        }
      ];
    };
  };
}
