{ inputs, ... }:

{
  flake.modules.nixos.sops =
    {
      config,
      lib,
      nix-private,
      sopsKey,
      ...
    }:
    let
      inherit (lib) mkIf;
    in
    {
      imports = [
        inputs.sops-nix.nixosModules.sops
      ];

      sops = {
        defaultSopsFile = "${nix-private}/secrets/${config.networking.hostName}/main.yaml";

        age = {
          sshKeyPaths = mkIf (sopsKey == "ssh") [ "/etc/ssh/ssh_host_ed25519_key" ];

          keyFile = mkIf (sopsKey == "age") "/var/lib/sops-nix/keys.txt";
        };

        # Secrets shared between hosts
        secrets = {
          "smtp/password" = {
            sopsFile = "${nix-private}/secrets/shared/main.yaml";
            group = "smtp";
            mode = "0440";
          };
        };
      };

      users.groups.smtp = { };
    };
}
