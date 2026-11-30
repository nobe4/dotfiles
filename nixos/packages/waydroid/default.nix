{ lib, pkgs, ... }:
let
  waydroid = pkgs.waydroid-nftables;
  desktopEnvironment = lib.concatStringsSep "," [
    "WAYLAND_DISPLAY"
    "DISPLAY"
    "XDG_RUNTIME_DIR"
    "DBUS_SESSION_BUS_ADDRESS"
    "XDG_DATA_HOME"
    "XDG_CONFIG_HOME"
    "XDG_CACHE_HOME"
  ];
in
{
  virtualisation.waydroid = {
    enable = true;
    package = waydroid;
  };
  systemd.services.waydroid-container.wantedBy = lib.mkForce [ ];

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "waydroid-shell";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.gnugrep
        pkgs.systemd
        pkgs.util-linux
        waydroid
      ];
      text = ''
        if [[ "''${1:-}" == --session && "$EUID" -ne 0 ]]; then
          trap 'waydroid session stop' EXIT
          trap 'exit 129' HUP
          trap 'exit 143' TERM
          waydroid session start &

          echo "Waiting for Android to boot..."
          deadline=$((SECONDS + 120))
          until [[ "$(timeout 5s waydroid prop get sys.boot_completed 2>/dev/null)" == 1 ]]; do
            if (( SECONDS >= deadline )); then
              echo "Android did not boot within 120 seconds. Check: waydroid log" >&2
              exit 1
            fi
            sleep 1
          done

          if ! waydroid app list | grep -Fx 'packageName: com.aurora.store' >/dev/null; then
            echo "Aurora Store is not installed."
            echo "Download its APK: https://auroraoss.com/"
            echo "Install: waydroid app install /path/to/AuroraStore.apk"
            echo "Open: waydroid app launch com.aurora.store"
          fi

          waydroid show-full-ui
          echo "Waydroid is running. Exit this shell to stop it."
          "$SHELL" -i
          exit
        fi

        if [[ "$#" -ne 0 ]]; then
          echo "Usage: waydroid-shell" >&2
          exit 2
        fi

        if [[ "$EUID" -ne 0 ]]; then
          if [[ -z "''${WAYLAND_DISPLAY:-}" ]]; then
            echo "Run waydroid-shell from a Wayland desktop session." >&2
            exit 1
          fi
          exec /run/wrappers/bin/sudo --preserve-env=${desktopEnvironment} -- "$0"
        fi

        if [[ "''${SUDO_UID:-0}" == 0 ]]; then
          echo "Run waydroid-shell as your desktop user, without sudo." >&2
          exit 1
        fi

        exec 9>/run/waydroid-shell.lock
        if ! flock --nonblock 9; then
          echo "Another Waydroid shell is already open." >&2
          exit 1
        fi

        # Keep root privileges here so shutdown never needs another password prompt.
        trap 'systemctl stop waydroid-container.service' EXIT
        trap 'exit 129' HUP
        trap 'exit 143' TERM
        systemctl start waydroid-container.service
        /run/wrappers/bin/sudo --user "#$SUDO_UID" \
          --preserve-env=${desktopEnvironment} -- "$0" --session 9>&-
      '';
    })
  ];
}
