{
  config,
  pkgs,
  ...
}:
let
  ports = import ./ports.nix;
in
{
  imports = [
    (import ../../../packages/age.nix { inherit pkgs; }).module
  ];
  config = {
    age.secrets.petit-chef-htpasswd.file = ../../../secrets/vangelis-petit-chef-htpasswd.age;

    services.traefik.dynamicConfigOptions.http = {
      middlewares.petit-chef-auth.basicAuth = {
        usersFile = "/run/credentials/traefik.service/htpasswd-petit-chef";
        removeHeader = true;
      };
      routers.petit-chef = {
        entryPoints = [ "https" ];
        rule = "Host(`petit-chef.nobe4.fr`)";
        service = "petit-chef";
        middlewares = [ "petit-chef-auth" ];
        tls.certResolver = "letsencrypt";
      };
      services.petit-chef.loadBalancer.servers = [
        { url = "http://localhost:${toString ports.petit-chef}"; }
      ];
    };

    systemd.services.traefik = {
      restartTriggers = [ config.age.secrets.petit-chef-htpasswd.file ];
      serviceConfig.LoadCredential = [
        "htpasswd-petit-chef:${config.age.secrets.petit-chef-htpasswd.path}"
      ];
    };

    users.groups.petit-chef.members = [
      "nobe4"
      "antoine"
    ];

    users.users.petit-chef = {
      isSystemUser = true;
      group = "petit-chef";
      home = "/var/lib/petit-chef";
    };

    systemd.services.petit-chef = {
      description = "petit-chef HTTP server";
      wantedBy = [ "multi-user.target" ];
      path = [ pkgs.nix ];
      environment = {
        HOME = "/var/lib/petit-chef";
        NIX_PATH = "nixpkgs=${pkgs.path}";
        PC_LISTEN_ADDR = "localhost:${toString ports.petit-chef}";
      };

      serviceConfig = {
        ExecStart = "/var/lib/petit-chef/petit-chef";
        User = "petit-chef";
        Group = "petit-chef";
        StateDirectory = "petit-chef";
        StateDirectoryMode = "2770";
        UMask = "0007";
        WorkingDirectory = "/var/lib/petit-chef";
        Restart = "on-failure";
      };
    };

    systemd.paths.petit-chef-restart = {
      wantedBy = [ "multi-user.target" ];
      after = [ "petit-chef.service" ];
      pathConfig.PathChanged = "/var/lib/petit-chef/petit-chef";
    };

    systemd.services.petit-chef-restart = {
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemctl restart petit-chef.service";
      };
    };
  };
}
