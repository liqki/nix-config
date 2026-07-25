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
          nil
          nixfmt
          (terraform.withPlugins (
            p: with p; [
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
