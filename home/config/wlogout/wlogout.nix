{ pkgs, ... }:

{
  xdg.configFile."wlogout/layout".text = ''
    {
        "label" : "lock",
        "action" : "loginctl lock-session",
        "text" : "Lock",
        "keybind" : "l"
    }
    {
        "label" : "hibernate",
        "action" : "systemctl hibernate",
        "text" : "Hibernate",
        "keybind" : "h"
    }
    {
        "label" : "logout",
        "action" : "loginctl terminate-user $USER",
        "text" : "Logout",
        "keybind" : "e"
    }
    {
        "label" : "shutdown",
        "action" : "systemctl poweroff",
        "text" : "Shutdown",
        "keybind" : "s"
    }
    {
        "label" : "suspend",
        "action" : "systemctl suspend",
        "text" : "Suspend",
        "keybind" : "u"
    }
    {
        "label" : "reboot",
        "action" : "systemctl reboot",
        "text" : "Reboot",
        "keybind" : "r"
    }
  '';

  xdg.configFile."wlogout/style.css".text = ''
    * {
        background-image: none;
        box-shadow: none;
    }

    window {
        background-color: rgba(12, 12, 12, 0.90);
    }

    button {
      border-radius: 4;
      border: 1px solid #343039;

      color: #d8d4dc;
      background-color: #1a181e;

      background-repeat: no-repeat;
      background-position: center 30%;
      background-size: 18%;


      margin: 4px;

      font-size: 16px;
    }

    button label {
      color: #d8d4dc;
      margin-top: 55px;
    }

    button:focus,
    button:active,
    button:hover {
      background-color: #f2eff5;
      border-color: #f2eff5;
      outline: none;
      box-shadow: none;
      text-shadow: none;
    }


    button:hover label,
    button:focus label,
    button:active label {
        color: #17141c;
    }

    #lock {
        background-image: image(
            url("${pkgs.wlogout}/share/wlogout/icons/lock.png")
        );
    }

    #logout {
        background-image: image(
            url("${pkgs.wlogout}/share/wlogout/icons/logout.png")
        );
    }

    #suspend {
        background-image: image(
            url("${pkgs.wlogout}/share/wlogout/icons/suspend.png")
        );
    }

    #hibernate {
        background-image: image(
            url("${pkgs.wlogout}/share/wlogout/icons/hibernate.png")
        );
    }

    #shutdown {
        background-image: image(
            url("${pkgs.wlogout}/share/wlogout/icons/shutdown.png")
        );
    }

    #reboot {
        background-image: image(
            url("${pkgs.wlogout}/share/wlogout/icons/reboot.png")
        );
    }
  '';
}
