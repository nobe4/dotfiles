{ pkgs, ... }:
let
  keys = import ../../packages/ssh_keys.nix;
  agenix = import ../../packages/age.nix { inherit pkgs; };
in
{
  imports = [
    ./hardware-configuration.nix
    ./brcm

    "${
      fetchGit {
        url = "https://github.com/NixOS/nixos-hardware.git";
        rev = "ea392e95934155edf72f1caece1d6ba4d05cbcbb";
      }
    }/apple/t2"

    ../../utils/ln.nix

    ../../users/nobe4.nix

    ../../packages/nix
    ../../packages/shell
    ../../packages/i18n.nix
    ../../packages/system.nix
    ../../packages/network/mdns.nix
    ../../packages/wayland/mini.nix
    ../../packages/kitty.nix
    ../../packages/bluetooth.nix
    ../../packages/network/mullvad
    ../../packages/1password.nix
    ../../packages/dev
    ../../packages/dev/pi.nix

    agenix.module
  ];

  # https://wiki.nixos.org/wiki/Specialisation
  specialisation.locked.configuration = {
    imports = [
      ../../packages/network/mullvad/lockdown.nix
      ../../../private/nixos/hosts/brahms/configuration.nix
    ];
  };

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [ intel-media-driver ];
  };

  # TODO: this might benefits from some refactoring, but using `ln` is not
  # possible anymore due to it being a reference to the repo's root only.
  # Bootstrap: point ~/.config/dotfiles at the repo checkout.
  system.userActivationScripts.dotfiles-link.text = ''
    ln --verbose --force --symbolic --no-target-directory \
      "/home/nobe4/dev/nobe4/dotfiles" \
      "/home/nobe4/.config/dotfiles" >> /tmp/ln-logs 2>&1

    ln --verbose --force --symbolic --no-target-directory \
      "/home/nobe4/dev/nobe4/dotfiles-private/" \
      "/home/nobe4/dev/nobe4/dotfiles/private" >> /tmp/ln-logs 2>&1
  '';

  # Don't require a password for sudo for nobe4.
  # This is important for colmena apply to work.
  security.sudo.extraRules = [
    {
      users = [ "nobe4" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  nix.settings.trusted-users = [
    "root"
    "nobe4"
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader = {
    systemd-boot = {
      enable = true;

      # macOS's boot is 100MB, so we need to limit the size.
      configurationLimit = 5;

      # on T2, EFI vars are blocked, so we can't confirm that the install was
      # successful. But it still installs the new version.
      graceful = true;
    };
    efi.efiSysMountPoint = "/boot";
  };

  users.users.nobe4 = {
    openssh.authorizedKeys.keys = [ keys.nobe4_verdi ];
  };
  services.openssh.enable = true;

  services.printing = {
    enable = true;
    drivers = [ pkgs.hplip ];
  };

  networking = {
    hostName = "brahms";

    networkmanager.enable = true;

    firewall = {
      allowedTCPPorts = [ 8080 ];
    };
  };

  console.keyMap = "colemak";

  services.logind.settings.Login.HandleLidSwitch = "ignore";

  users.users.nobe4 = {
    packages = with pkgs; [
      vlc
      firefox
      brightnessctl
      agenix.cli
    ];
  };

  system.stateVersion = "26.05"; # Do not change, see https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion.
}
