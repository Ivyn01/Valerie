{ pkgs, ... }:

let
  asus-gpu-mode = pkgs.writeShellScriptBin "asus-gpu-mode" ''
    #!/usr/bin/env bash
    set -euo pipefail

    get_property() {
      busctl get-property \
        xyz.ljones.Asusd \
        "$1" \
        xyz.ljones.AsusArmoury \
        CurrentValue |
        awk '{print $2}'
    }

    get_queued_property() {
      busctl get-property \
        xyz.ljones.Asusd \
        "$1" \
        xyz.ljones.AsusArmoury \
        QueuedGpuValue |
        awk '{print $2}'
    }

    notify() {
      notify-send "ASUS GPU Mode" "$1"
    }

    mode="''${1:-}"

    case "$mode" in
      eco)
        target_mux=1
        target_dgpu=1
        target_name="Eco"
        ;;
      standard)
        target_mux=1
        target_dgpu=0
        target_name="Standard"
        ;;
      ultimate)
        target_mux=0
        target_dgpu=0
        target_name="Ultimate"
        ;;
      *)
        notify "Unknown GPU mode: $mode"
        exit 1
        ;;
    esac

    current_mux="$(get_property /xyz/ljones/asus_armoury/gpu_mux_mode)"
    current_dgpu="$(get_property /xyz/ljones/asus_armoury/dgpu_disable)"

    # Already in the requested mode.
    if [[ "$current_mux" == "$target_mux" &&
          "$current_dgpu" == "$target_dgpu" ]]; then
      notify "$target_name is already active."
      exit 0
    fi

    # ASUS does not support a direct Ultimate → Eco transition.
    # Standard must be used as the intermediate mode.
    if [[ "$current_mux" == "0" &&
          "$current_dgpu" == "0" &&
          "$target_mux" == "1" &&
          "$target_dgpu" == "1" ]]; then
     notify "Ultimate → Eco is not supported. Switch to Standard first."
     exit 1
    fi

    # Queue the complete target state.
    asusctl armoury set gpu_mux_mode "$target_mux" >/dev/null
    asusctl armoury set dgpu_disable "$target_dgpu" >/dev/null

    queued_mux="$(
      get_queued_property /xyz/ljones/asus_armoury/gpu_mux_mode
    )"

    queued_dgpu="$(
      get_queued_property /xyz/ljones/asus_armoury/dgpu_disable
    )"

    # Never offer a reboot if the complete target state was not queued.
    if [[ "$queued_mux" != "$target_mux" ||
          "$queued_dgpu" != "$target_dgpu" ]]; then
      notify "Failed to queue $target_name. Nothing was rebooted."
      exit 1
    fi

    choice="$(
      printf '%s\n' \
        "Reboot now" \
        "Not now" |
      walker --dmenu --placeholder "$target_name queued — reboot required"
    )"

    case "$choice" in
      "Reboot now")
        systemctl reboot
        ;;
      *)
        notify "$target_name queued. Reboot when you're ready."
        ;;
    esac
  '';

  asus-power-mode = pkgs.writeShellScriptBin "asus-power-mode" ''
    #!/usr/bin/env bash
    set -euo pipefail

    mode="''${1:-}"

    case "$mode" in
      silent)
        profile="Quiet"
        name="Silent"
        ;;
      performance)
        profile="Balanced"
        name="Performance"
        ;;
      turbo)
        profile="Performance"
        name="Turbo"
        ;;
      *)
        notify-send "ASUS Power Mode" "Unknown power mode: $mode"
        exit 1
        ;;
    esac

    asusctl profile set "$profile"

    notify-send \
      "ASUS Power Mode" \
      "$name → $profile"
  '';

  asus-modes = pkgs.writeShellScriptBin "asus-modes" ''
    #!/usr/bin/env bash
    set -euo pipefail

    get_property() {
      busctl get-property \
        xyz.ljones.Asusd \
        "$1" \
        xyz.ljones.AsusArmoury \
        CurrentValue |
        awk '{print $2}'
    }

    get_gpu_mode() {
      local mux dgpu

      mux="$(get_property /xyz/ljones/asus_armoury/gpu_mux_mode)"
      dgpu="$(get_property /xyz/ljones/asus_armoury/dgpu_disable)"

      case "$mux:$dgpu" in
        1:1) echo "Eco" ;;
        1:0) echo "Standard" ;;
        0:0) echo "Ultimate" ;;
        *)   echo "Unknown" ;;
      esac
    }

    get_power_mode() {
      local profile

      profile="$(
        asusctl profile get |
        awk -F': ' '/^Active profile:/ {print $2}'
      )"

      case "$profile" in
        Quiet)       echo "Silent" ;;
        Balanced)    echo "Performance" ;;
        Performance) echo "Turbo" ;;
        *)           echo "Unknown" ;;
      esac
    }

    main_menu() {
      local gpu power choice

      gpu="$(get_gpu_mode)"
      power="$(get_power_mode)"

      choice="$(
        printf '%s\n' \
          "GPU Mode    • $gpu" \
          "Power Mode  • $power" \
          "ROG Control Center" |
        walker --dmenu --placeholder "ASUS Modes"
      )"

      case "$choice" in
        "GPU Mode    • $gpu")
          gpu_menu
          ;;
        "Power Mode  • $power")
          power_menu
          ;;
        "ROG Control Center")
          exec rog-control-center
          ;;
      esac
    }

    gpu_menu() {
      local current choice

      current="$(get_gpu_mode)"

      choice="$(
        printf '%s\n' \
          "$([[ "$current" == "Eco" ]] && printf '● ' || printf '  ')Eco" \
          "$([[ "$current" == "Standard" ]] && printf '● ' || printf '  ')Standard" \
          "$([[ "$current" == "Ultimate" ]] && printf '● ' || printf '  ')Ultimate" |
        walker --dmenu --placeholder "GPU Mode"
      )"

      case "$choice" in
        *Eco)
          asus-gpu-mode eco
          ;;
        *Standard)
          asus-gpu-mode standard
          ;;
        *Ultimate)
          asus-gpu-mode ultimate
          ;;
      esac
    }

    power_menu() {
      local current choice

      current="$(get_power_mode)"

      choice="$(
        printf '%s\n' \
          "$([[ "$current" == "Silent" ]] && printf '● ' || printf '  ')Silent" \
          "$([[ "$current" == "Performance" ]] && printf '● ' || printf '  ')Performance" \
          "$([[ "$current" == "Turbo" ]] && printf '● ' || printf '  ')Turbo" |
        walker --dmenu --placeholder "Power Mode"
      )"

      case "$choice" in
        *Silent)
          asus-power-mode silent
          ;;
        *Performance)
          asus-power-mode performance
          ;;
        *Turbo)
          asus-power-mode turbo
          ;;
      esac
    }

    main_menu
  '';

in
{
  home.packages = [
    asus-modes
    asus-gpu-mode
    asus-power-mode
  ];
}
