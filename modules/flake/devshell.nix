{ inputs, ... }:

{
  perSystem =
    { system, ... }:
    let
      pkgs = import inputs.nixpkgs {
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
              hashicorp_null
              hashicorp_external
              bpg_proxmox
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
