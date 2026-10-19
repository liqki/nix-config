{ config, inputs, ... }:

{
  sops = {
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";

    secrets = {
      "terraform-env" = {
        sopsFile = "${inputs.nix-private}/secrets/nixda/terraform.env";
        path = "${config.home.homeDirectory}/.config/sops-nix/secrets/terraform.env";
        format = "dotenv";
      };
    };
  };
}
