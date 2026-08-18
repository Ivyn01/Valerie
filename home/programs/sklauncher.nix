{ lib, pkgs, ... }:

let

  jdk21fx = pkgs.jdk21.override {
    enableJavaFX = true;
  };

  minecraftJdk = pkgs.jdk25;

  minecraftJava25Shim = pkgs.writeShellScript "minecraft-java25" ''
    exec ${minecraftJdk}/bin/java "$@"
  '';

  sklauncherJar = pkgs.fetchurl {
    url = "https://skmedix.pl/binaries/skl/3.2.18/SKlauncher-3.2.18.jar";
    hash = "sha256-Jac+N3Ch2NFLzlPokg4uiTqsw8cV0Psi+HjvIJDQOGM=";
  };

  sklauncher = pkgs.writeShellScriptBin "sklauncher" ''
    #!/usr/bin/env bash
    set -euo pipefail

    export LD_LIBRARY_PATH="${pkgs.libglvnd}/lib:/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    mux="$(
      busctl get-property \
        xyz.ljones.Asusd \
        /xyz/ljones/asus_armoury/gpu_mux_mode \
        xyz.ljones.AsusArmoury \
        CurrentValue |
      awk '{print $2}'
    )"

    dgpu="$(
      busctl get-property \
        xyz.ljones.Asusd \
        /xyz/ljones/asus_armoury/dgpu_disable \
        xyz.ljones.AsusArmoury \
        CurrentValue |
      awk '{print $2}'
    )"

    java_args=(
      "-Dglass.gtk.uiScale=2.0"
      "-jar"
      "${sklauncherJar}"
    )

    # Standard / Hybrid:
    # desktop stays on AMD, explicitly run Java on the NVIDIA GPU.
    if [[ "$mux" == "1" && "$dgpu" == "0" ]]; then
      exec nvidia-offload java "''${java_args[@]}"
    fi

    # Eco:
    # dGPU is disabled, so Java naturally runs on the AMD iGPU.
    #
    # Ultimate:
    # NVIDIA is already the active display GPU, so normal Java uses it.
    exec java "''${java_args[@]}"
  '';

in
{
  home.packages = [
    sklauncher
  ];

  home.activation.minecraftJavaShim =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      ${pkgs.coreutils}/bin/install \
        -Dm755 \
        ${minecraftJava25Shim} \
        "$HOME/.local/bin/minecraft-java25"
    '';

  xdg.desktopEntries.sklauncher = {
    name = "SKLauncher";
    genericName = "Minecraft Launcher";
    comment = "Minecraft launcher";
    exec = "sklauncher";
    terminal = false;
    categories = [ "Game" ];
    icon = "applications-games";
  };
}
