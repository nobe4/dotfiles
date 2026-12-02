# mullvad as a service, auto-start and set settings.
{ lib, pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.makeAutostartItem {
      name = "mullvad-vpn";
      package = pkgs.mullvad-vpn;
    })
  ];

  services.mullvad-vpn = {
    enableEarlyBootBlocking = true;
  };

  systemd.services.mullvad-early-boot-blocking.restartIfChanged = false;

  environment.etc."mullvad-vpn/settings.json".text = lib.mkForce (
    builtins.toJSON (
      import ./settings.nix {
        lockdown_mode = true;
        auto_connect = true;
      }
    )
  );
}
