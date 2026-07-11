{ config, ... }:

{
  flake.modules.homeManager.desktop.imports = with config.flake.modules.homeManager; [
    alacritty
    plasma
    theme
    vicinae
    vscode
    zen
  ];
}
