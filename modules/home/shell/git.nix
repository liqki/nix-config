{
  flake.modules.homeManager.git =
    { primaryUser, private, ... }:
    {
      programs.git = {
        enable = true;
        settings = {
          user = {
            name = private.users.${primaryUser}.github_username;
            email = private.users.${primaryUser}.email;
          };

          init.defaultBranch = "main";
          pull.rebase = true;
        };
      };
    };
}
