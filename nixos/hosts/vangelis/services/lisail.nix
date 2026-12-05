{
  pkgs,
  ...
}:
let
  ports = import ./ports.nix;
in
{
  config = {

    # Users
    users.groups.lisail.members = [
      "nobe4"
      "tpoulet"
    ];

    security.sudo.extraRules = [
      {
        groups = [ "lisail" ];
        runAs = "root";
        commands =
          map
            (command: {
              inherit command;
              options = [ "NOPASSWD" ];
            })
            [
              "/run/current-system/sw/bin/systemctl ^(start|stop|restart|reload|reset-failed) lisail([.]service)?$"
              "/run/current-system/sw/bin/systemctl ^--no-pager status lisail([.]service)?$"
              "/run/current-system/sw/bin/journalctl ^--no-pager --follow --unit lisail([.]service)?$"
            ];
      }
    ];

    users.users.lisail = {
      isSystemUser = true;
      group = "lisail";
      home = "/var/lib/lisail";
    };

    # Systemd
    systemd.services.lisail = {
      description = "Lisail HTTP server";
      wantedBy = [ "multi-user.target" ];
      path = [ pkgs.nix ];
      environment = {
        HOME = "/var/lib/lisail";
        NIX_PATH = "nixpkgs=${pkgs.path}";
        LISAIL_PORT = "${toString ports.lisail}";
      };
      serviceConfig = {
        ExecStart = "/var/lib/lisail/lisail";
        User = "lisail";
        Group = "lisail";
        StateDirectory = "lisail";
        StateDirectoryMode = "2770";
        UMask = "0007";
        WorkingDirectory = "/var/lib/lisail";
        Restart = "on-failure";

        # Preserve the sandbox previously implied by DynamicUser.
        PrivateTmp = "disconnected";
        RemoveIPC = true;
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        NoNewPrivileges = true;
        RestrictSUIDSGID = true;
      };
    };

    systemd.paths.lisail-restart = {
      wantedBy = [ "multi-user.target" ];
      after = [ "lisail.service" ];
      pathConfig.PathChanged = "/var/lib/lisail/lisail";
    };

    systemd.services.lisail-restart = {
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemctl restart lisail.service";
      };
    };

    # HTTP
    users.users.nginx.extraGroups = [ "lisail" ];
    systemd.tmpfiles.rules = [
      "d /var/lib/lisail 2770 lisail lisail -"
    ];

    services.traefik.dynamicConfigOptions.http = {
      routers.lisail = {
        entryPoints = [ "https" ];
        rule = "Host(`lisail.org`)";
        service = "lisail";
        middlewares = [
          "lisail-404"
          "lisail-5xx"
        ];
        tls.certResolver = "letsencrypt";
      };
    };

    services.traefik.dynamicConfigOptions.http.services.lisail.loadBalancer.servers = [
      { url = "http://127.0.0.1:${toString ports.lisail}"; }
    ];

    services.traefik.dynamicConfigOptions.http.middlewares.lisail-5xx.errors = {
      status = [ "502-504" ];
      service = "lisail-errors";
      query = "/5XX.html";
    };
    services.traefik.dynamicConfigOptions.http.middlewares.lisail-404.errors = {
      status = [ "404" ];
      service = "lisail-errors";
      query = "/404.html";
    };

    services.traefik.dynamicConfigOptions.http.services.lisail-errors.loadBalancer.servers = [
      { url = "http://127.0.0.1:${toString ports.lisail_errors}"; }
    ];

    services.nginx.virtualHosts.lisail-errors = {
      listen = [
        {
          addr = "127.0.0.1";
          port = ports.lisail_errors;
        }
      ];
      root = "/var/lib/lisail/static";
      extraConfig = ''
        add_header Cache-Control "no-store" always;
      '';
      locations."= /404.html".tryFiles = "$uri =503";
      locations."= /5XX.html".tryFiles = "$uri =503";
      locations."/".extraConfig = "return 404;";
    };
  };
}
