{ private, ... }:

let
  domain = private.testing_domain;
in
{
  # reverse proxy for proxmox host
  services.caddy.virtualHosts."${domain}" = {
    useACMEHost = domain;
    extraConfig = ''
      reverse_proxy https://192.168.178.254:8006 {
        transport http {
          tls_insecure_skip_verify
        }
      }
    '';
  };
}
