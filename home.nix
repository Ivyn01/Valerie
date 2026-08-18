{ config, lib, pkgs, inputs, ... }:

{

  imports = [
    ./home/packages.nix
    ./home/session.nix
    ./home/hyprlock.nix
    ./home/hypridle.nix
    ./home/config/wlogout/wlogout.nix
    ./home/config/fastfetch/fastfetch.nix
    ./home/programs/asus-modes.nix
    ./home/programs/sklauncher.nix
    ./home/config/waybar/waybar.nix

  ];

  home.username = "ivyn";
  home.homeDirectory = "/home/ivyn";

  home.stateVersion = "26.05";

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 18;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;

    theme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-gtk-theme;
    };
    iconTheme = {
      name = "Luna-Noir";
      package = pkgs.colloid-icon-theme;
    };
    font = {
      name = "Noto Sans";
      size = 11;
    };

  };

  xdg.dataFile."icons/Luna-Noir/index.theme".source =
  ./assets/Luna-Noir/index.theme;

  xdg.dataFile."icons/Luna-Noir/places/scalable/folder.svg".source =
  ./assets/Luna-Noir/places/scalable/folder.svg;

  xdg.dataFile."icons/Luna-Noir/places/scalable/user-desktop.svg".source =
  ./assets/Luna-Noir/places/scalable/user-desktop.svg;

  xdg.dataFile."valerie/wallpapers/58.jpg".source =
  ./assets/58.jpg;


  xdg.configFile."gtk-3.0/gtk.css".source =
  ./home/config/gtk/gtk.css;

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;

    lfs.enable = true;

    settings = {
      user = {
        name = "Ivyn";
        email = "amay.stu@gmail.com";
      };

      init.defaultBranch = "main";

      pull.rebase = false;

      credential.helper = "store";

      push.autoSetupRemote = true;

      core.editor = "nvim";

      alias = {
        st = "status";
        co = "checkout";
        br = "branch";
        cm = "commit";
        lg = "log --graph --decorate --oneline --all";
        last = "log -1 HEAD";
      };
    };
  };

  programs.yazi = {
    enable = true;

    plugins = {
      wl-clipboard = pkgs.yaziPlugins.wl-clipboard;
    };
  };

  programs.starship = {
    enable = true;
  };

  services.swaync = {
    enable = true;

    settings = builtins.fromJSON (
      builtins.readFile ./home/config/swaync/config.json
    );

    style = builtins.readFile ./home/config/swaync/style.css;
  };

  home.activation.easyeffectsConfig =
	  lib.hm.dag.entryAfter [ "writeBoundary" ] ''
	  ${pkgs.coreutils}/bin/install -Dm644 \
	  ${./home/config/easyeffects/db/easyeffectsrc} \
	  "$HOME/.config/easyeffects/db/easyeffectsrc"

	  ${pkgs.coreutils}/bin/install -Dm644 \
	  ${./home/config/easyeffects/db/expanderrc} \
	  "$HOME/.config/easyeffects/db/expanderrc"

	  ${pkgs.coreutils}/bin/install -Dm644 \
	  ${./home/config/easyeffects/db/filterrc} \
	  "$HOME/.config/easyeffects/db/filterrc"

	  ${pkgs.coreutils}/bin/install -Dm644 \
	  ${./home/config/easyeffects/db/rnnoiserc} \
	  "$HOME/.config/easyeffects/db/rnnoiserc"

	  ${pkgs.coreutils}/bin/install -Dm644 \
	  ${./home/config/easyeffects/db/deepfilternetrc} \
	  "$HOME/.config/easyeffects/db/deepfilternetrc"
	  '';

  programs.zsh = {
    enable = true;

    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      path = "$HOME/.zsh_history";
    };

    shellAliases = {
      ll = "eza -lh";
      la = "eza -lha";
      ls = "eza";
      cat = "bat";
      grep = "rg";
      ".." = "cd ..";
      "..." = "cd ../..";
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#nixos";
      "ff" = "fastfetch";
    };

    initContent = ''
      eval "$(zoxide init zsh)"
      if [[ -n "$KITTY_WINDOW_ID" ]]; then
        fastfetch
      fi
    '';
  };

  programs = {
    zoxide.enable = true;
    fzf.enable = true;
    eza.enable = true;
    bat.enable = true;
  };



  xdg = {
    enable = true;

    configFile = {
      "hypr/hyprland.lua".source =
      ./home/config/hypr/hyprland.lua;

      "hypr/scripts/brightness.sh" = {
        source = ./home/config/hypr/scripts/brightness.sh;
        force = true;
       };


      "hypr/scripts/battery-monitor.sh" = {
	      source = ./home/config/hypr/scripts/battery-monitor.sh;
	      force = true;
      };

      "hypr/scripts/keyboard-layout.sh" = {
	      source = ./home/config/hypr/scripts/keyboard-layout.sh;
	      force = true;
      };

      "hypr/scripts/mic.sh" = {
	      source = ./home/config/hypr/scripts/mic.sh;
	      force = true;
      };

      "hypr/scripts/screenshot.sh" = {
	      source = ./home/config/hypr/scripts/screenshot.sh;
	      force = true;
      };

      "hypr/scripts/startup.sh" = {
	      source = ./home/config/hypr/scripts/startup.sh;
	      force = true;
      };

      "hypr/scripts/volume.sh" = {
	      source = ./home/config/hypr/scripts/volume.sh;
	      force = true;
      };

      "hypr/scripts/wifi-menu.sh" = {
	      source = ./home/config/hypr/scripts/wifi-menu.sh;
	      force = true;
      };

      "hypr/hyprpaper.conf".source =
	      ./home/config/hypr/hyprpaper.conf;

      "kitty/kitty.conf".source =
	      ./home/config/kitty/kitty.conf;

      "walker/config.toml".source =
	      ./home/config/walker/config.toml;

      "walker/themes/valerie/layout.xml".source =
	      ./home/config/walker/themes/valerie/layout.xml;

      "walker/themes/valerie/item_desktopapplications.xml".source =
	      ./home/config/walker/themes/valerie/item_desktopapplications.xml;

      "walker/themes/valerie/item_runner.xml".source =
	      ./home/config/walker/themes/valerie/item_runner.xml;

      "walker/themes/valerie/style.css".source =
	      ./home/config/walker/themes/valerie/style.css;

      "starship.toml".source =
	      ./home/starship.toml;

      "yazi/yazi.toml".source =
      ./home/config/yazi/yazi.toml;

      "yazi/theme.toml".source =
      ./home/config/yazi/theme.toml;

      "yazi/keymap.toml".source =
      ./home/config/yazi/keymap.toml;
      };

    mimeApps = {
      enable = true;

      defaultApplications = {
        "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
        "image/png" = [ "org.gnome.Loupe.desktop" ];
        "image/webp" = [ "org.gnome.Loupe.desktop" ];
        "image/gif" = [ "org.gnome.Loupe.desktop" ];
        "image/bmp" = [ "org.gnome.Loupe.desktop" ];
        "image/tiff" = [ "org.gnome.Loupe.desktop" ];
        "image/svg+xml" = [ "org.gnome.Loupe.desktop" ];
        "image/x-xpixmap" = [ "org.gnome.Loupe.desktop" ];
        "image/heic" = [ "org.gnome.Loupe.desktop" ];
        "image/heif" = [ "org.gnome.Loupe.desktop" ];
	"application/pdf" = [ "org.pwmt.zathura.desktop" ];
      };
    };
  };


	dconf.settings = {
	  "org/nemo/window-state" = {
	    start-with-location-bar = true;
	    start-with-menu-bar = false;
	    start-with-sidebar = true;
	    start-with-status-bar = false;
	    start-with-toolbar = false;

	    side-pane-view = "places";
	    sidebar-width = 170;
	  };

	  "org/nemo/preferences" = {
	    default-folder-viewer = "icon-view";
	    default-sort-order = "name";
	    default-sort-in-reverse-order = false;

	    show-home-icon-toolbar = false;
	    show-computer-icon-toolbar = false;
	    show-new-folder-icon-toolbar = false;
	    show-open-in-terminal-toolbar = false;
	    show-reload-icon-toolbar = false;
	    show-show-thumbnails-toolbar = false;
	    show-toggle-extra-pane-toolbar = false;

	    show-previous-icon-toolbar = true;
	    show-next-icon-toolbar = true;
	    show-up-icon-toolbar = true;
	    show-search-icon-toolbar = true;
	  };

	  "org/nemo/icon-view" = {
	    default-zoom-level = "standard";
	    labels-beside-icons = false;
	    default-use-tighter-layout = false;
	  };
	};

}
