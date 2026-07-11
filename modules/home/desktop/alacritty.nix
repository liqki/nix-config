{
  flake.modules.homeManager.alacritty = {
    programs.alacritty = {
      enable = true;

      settings = {
        window = {
          padding = {
            x = 4;
            y = 8;
          };
          dimensions = {
            columns = 130;
            lines = 40;
          };
          decorations = "full";
          opacity = 1;
          startup_mode = "Windowed";
          title = "Alacritty";
          dynamic_title = true;
          decorations_theme_variant = "None";
        };

        font =
          let
            firaCode = style: {
              family = "Fira Code Nerd Font";
              inherit style;
            };
          in
          {
            size = 12;
            normal = firaCode "Regular";
            bold = firaCode "Bold";
            italic = firaCode "Italic";
            bold_italic = firaCode "Bold Italic";
          };

        cursor = {
          style = {
            shape = "Beam";
            blinking = "always";
          };
          blink_interval = 500;
          blink_timeout = 0;
        };

        env = {
          TERM = "xterm-256color";
        };

        general.live_config_reload = true;
      };
    };
  };
}
