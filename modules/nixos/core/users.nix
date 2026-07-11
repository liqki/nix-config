{
  flake.modules.nixos.users =
    { config, primaryUser, ... }:
    let
      passwordSecret = "users/${primaryUser}/password";
    in
    {
      users = {
        mutableUsers = false;

        users = {
          ${primaryUser} = {
            isNormalUser = true;
            uid = 1000;

            group = primaryUser;

            extraGroups = [
              "wheel"
              "networkmanager"
            ];

            # TODO: Add hashed password file using secrets
            hashedPasswordFile = config.sops.secrets.${passwordSecret}.path;
            # password = "test";
          };
        };

        groups = {
          ${primaryUser}.gid = 1000;
        };
      };
    };
}
