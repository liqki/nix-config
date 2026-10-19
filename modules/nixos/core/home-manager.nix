flakeArgs:

{
  flake.modules.nixos.home-manager =
    {
      config,
      nix-private,
      primaryUser,
      private,
      ...
    }:
    let
      inherit (config.networking) hostName;
    in
    {
      imports = [
        flakeArgs.inputs.home-manager.nixosModules.home-manager
      ];

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";

        users.${primaryUser}.imports = [
          flakeArgs.config.flake.modules.homeManager.core
          {
            home.homeDirectory = config.users.users.${primaryUser}.home;
          }
        ];

        extraSpecialArgs = {
          inherit (flakeArgs) inputs;
          inherit nix-private primaryUser private;
          configName = "nixos_${hostName}";
        };
      };
    };
}
