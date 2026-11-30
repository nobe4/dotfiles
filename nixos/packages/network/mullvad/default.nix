{ config, pkgs, ... }:
{
  imports = [
    (import ../../age.nix { inherit pkgs; }).module
  ];

  services.mullvad-vpn = {
    enable = true;
    package = pkgs.mullvad-vpn; # enables the GUI
  };

  age.secrets.mullvad-account-number.file = ../../../secrets/mullvad-account-number.age;
  systemd.services.mullvad-login = {
    wantedBy = [ "multi-user.target" ];
    requires = [ "mullvad-daemon.service" ];
    after = [ "mullvad-daemon.service" ];
    restartTriggers = [ config.age.secrets.mullvad-account-number.file ];
    script = ''
      exec ${config.services.mullvad-vpn.package}/bin/mullvad account login \
        "$(< "${config.age.secrets.mullvad-account-number.path}")"
    '';
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      StandardOutput = "null";
      StandardError = "journal";
    };
  };
}
