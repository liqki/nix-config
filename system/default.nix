{ ... }:

{
  imports = [
    ./laptop
    ./bluetooth.nix
    ./garbage-collection.nix
    ./packages.nix
    ./sddm.nix
    ./tailscale.nix
  ];
}
