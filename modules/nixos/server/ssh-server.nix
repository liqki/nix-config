{
  flake.modules.nixos.ssh-server =
    { primaryUser, sshKeys, ... }:
    {
      services.openssh = {
        enable = true;

        settings = {
          PasswordAuthentication = false;
          PermitRootLogin = "no";
        };
      };

      users.users.${primaryUser} = {
        openssh.authorizedKeys.keys = sshKeys;
      };
    };
}
