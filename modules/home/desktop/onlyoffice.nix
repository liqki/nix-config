{
  flake.modules.homeManager.onlyoffice = {
    programs.onlyoffice = {
      enable = true;

      # TODO: add declarative settings
      # settings = {

      # }
    };
  };
}
