{ inputs, ... }:

{
  imports = [
    inputs.nix-private.homeModules.nix-private
    inputs.plasma-manager.homeModules.plasma-manager
    inputs.zen-browser.homeModules.twilight

    ./terminal
    ./git.nix
    ./packages.nix
    ./plasma.nix
    ./rbw.nix
    ./ssh.nix
    ./vicinae.nix
    ./vscode.nix
    ./zen.nix
  ];

  home.username = "leon";
  home.homeDirectory = "/home/leon";
  programs.home-manager.enable = true;

  home.stateVersion = "26.05";
}
