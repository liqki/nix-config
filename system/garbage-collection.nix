{ ... }:

{
  nix.gc = {
    automatic = true;
    dates = "weekly";
    persistent = true;
    options = "--delete-older-than 10d";
  };

  nix.settings.auto-optimise-store = true;
}
