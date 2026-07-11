flakeArgs: {
  flake.modules.homeManager.theme = {
    imports = [
      flakeArgs.inputs.catppuccin.homeModules.catppuccin
    ];

    catppuccin = {
      enable = true;
      flavor = "mocha";
    };
  };
}
