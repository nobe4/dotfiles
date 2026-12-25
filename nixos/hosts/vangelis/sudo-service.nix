# allow systemd service commands for group.
{ group, service }:
{ lib, ... }:
let
  unit = "${lib.escapeRegex service}([.]service)?";
in
{
  security.sudo.extraRules = [
    {
      groups = [ group ];
      runAs = "root";
      commands =
        map
          (command: {
            inherit command;
            options = [ "NOPASSWD" ];
          })
          [
            "/run/current-system/sw/bin/systemctl ^(start|stop|restart|reload|reset-failed) ${unit}$"
            "/run/current-system/sw/bin/systemctl ^--no-pager status ${unit}$"
            "/run/current-system/sw/bin/journalctl ^--no-pager --follow --unit ${unit}$"
          ];
    }
  ];
}
