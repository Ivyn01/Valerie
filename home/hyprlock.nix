{ config, ... }:

{
  programs.hyprlock = {
    enable = true;

    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
        immediate_render = true;
      };

      background = [
        {
          monitor = "";
          path = "${config.home.homeDirectory}/.local/share/valerie/wallpapers/58.jpg";

          blur_passes = 3;
          blur_size = 8;

          noise = 0.0117;
          contrast = 0.85;
          brightness = 0.65;
          vibrancy = 0.10;
          vibrancy_darkness = 0.05;
        }
      ];

      label = [
        {
          monitor = "";
          text = "Valerie";

          color = "rgb(242, 240, 245)";
          font_size = 32;
          font_family = "Noto Sans";

          position = "0, 80";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "";
          text = "Welcome back, ivyn";

          color = "rgba(196, 181, 253, 0.85)";
          font_size = 20;
          font_family = "Noto Sans";

          position = "0, 15";
          halign = "center";
          valign = "center";
        }

        {
          monitor = "";
          text = "$TIME";

          color = "rgb(242, 240, 245)";
          font_size = 32;
          font_family = "Noto Sans";

          position = "0, -55";
          halign = "center";
          valign = "center";
        }
      ];

      "input-field" = [
        {
          monitor = "";

          size = "320, 58";
          position = "0, -135";

          halign = "center";
          valign = "center";

          dots_center = true;
          fade_on_empty = false;

          outer_color = "rgba(196, 181, 253, 0.45)";
          inner_color = "rgba(17, 17, 20, 0.70)";

          font_color = "rgb(242, 240, 245)";
          font_family = "Noto Sans";
          font_size = 18;

          outline_thickness = 2;
          rounding = 14;

          placeholder_text = "<span foreground='##92909A'>Password</span>";

          fail_color = "rgba(248, 113, 113, 0.85)";
          fail_text = "<i>Authentication failed</i>";

          capslock_color = "rgba(196, 181, 253, 0.85)";
        }
      ];
    };
  };
}
