{
  flake.modules.nixos.users =
    {
      config,
      primaryUser,
      fullName,
      extraGroups,
      hashedPassword,
      ...
    }:
    {
      users = {
        mutableUsers = false;

        users = {
          ${primaryUser} = {
            isNormalUser = true;
            description = fullName;
            uid = 1000;

            group = primaryUser;

            extraGroups = [
              "wheel"
              "networkmanager"
            ]
            ++ extraGroups;

            hashedPassword = hashedPassword;
          };
        };

        groups = {
          ${primaryUser}.gid = 1000;
        };
      };
    };
}
