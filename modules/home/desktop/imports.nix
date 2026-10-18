{ config, ... }:

{
  flake.modules.homeManager.desktop.imports = with config.flake.modules.homeManager; [
    alacritty
    onlyoffice
    plasma
    theme
    vicinae
    vscode
    zen
  ];
}
