{ pkgs, inputs, ... }:

{
  home.packages = (with pkgs; [
    discord
    easyeffects
    vscode
    loupe
    xdg-utils
    xeyes
    xprop
    nodejs
    grim
    slurp
    wl-clipboard
    swappy
    libnotify
    starship
    zoxide
    eza
    bat
    fzf
    ripgrep
    fd
    hyprshot
    wev
    swaynotificationcenter
    walker
    elephant
    zathura
    vanilla-dmz
    colloid-gtk-theme
    colloid-icon-theme
    nemo
    glib
    nwg-displays
    ffmpeg
    jq
    poppler
    resvg
    imagemagick
    chafa
    wlogout
  ])
  ++ [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
