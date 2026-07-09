{ config, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "liqki";
        email = config.private.email;
      };

      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };
}
