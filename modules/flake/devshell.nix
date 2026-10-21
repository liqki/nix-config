{ inputs, ... }:

{
  perSystem =
    { system, ... }:
    let
      pkgs = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          jq
          just
          just-lsp
          nil
          nixfmt
          (terraform.withPlugins (
            p: with p; [
              bpg_proxmox
              hashicorp_external
              hashicorp_null
              trozz_pocketid
            ]
          ))
          tflint
        ];

        # Terraform secrets are managed using sops and symlinked to a stable path
        shellHook = ''
          set -a
          source ~/.config/sops-nix/secrets/terraform.env
          set +a
        '';
      };
    };
}
