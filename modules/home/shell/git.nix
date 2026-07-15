{
  flake.modules.homeManager.git =
    { config, primaryUser, ... }:
    {
      programs.git = {
        enable = true;
        settings = {
          user = {
            name = config.private.users.${primaryUser}.github_username;
            email = config.private.users.${primaryUser}.email;
          };

          init.defaultBranch = "main";
          pull.rebase = true;
        };
      };
    };
}
