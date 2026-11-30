# nix-shell -p apacheHttpd --run 'htpasswd -nB <username>'
# Replace htpasswd with in-app auth
# and https://doc.traefik.io/traefik/reference/routing-configuration/http/middlewares/ratelimit/
{
  config,
  ...
}:
{
  services.nginx.enable = true;

  services.traefik = {
    enable = true;
    staticConfigOptions = {
      entryPoints = {
        http = {
          address = ":80";
          http.redirections.entryPoint = {
            to = "https";
            scheme = "https";
            permanent = true;
          };
        };
        https.address = ":443";
      };

      certificatesResolvers.letsencrypt.acme = {
        storage = "${config.services.traefik.dataDir}/acme.json";
        httpChallenge.entryPoint = "http";
      };
    };
  };
}
