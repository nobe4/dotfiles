{ config, pkgs, ... }:
{
  services.mullvad-vpn = {
    enable = true;
    package = pkgs.mullvad-vpn; # enables the GUI
  };

  systemd.services.mullvad-daemon = {
    after = [ "time-set.target" ];
    restartIfChanged = true;
    restartTriggers = [
      config.environment.etc."mullvad-vpn/settings.json".source
    ];
  };

  # https://wiki.nixos.org/wiki/Mullvad_VPN#Declarative_configuration
  environment.etc."mullvad-vpn/settings.json".text = builtins.toJSON (import ./settings.nix { });
}
