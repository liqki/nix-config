{ config, ... }:

{
  nixosHosts.nixda = {
    primaryUser = "leon";
    fullName = "Leon";
    hashedPassword = "$y$j9T$y1EUixDUXUGDE5VsQnwCQ1$tYbzDQhu5h1UTrt5RQmV/c1Bt5bsFgD0RSjfS7WWeb3";
    system = "x86_64-linux";

    modules = [
      ./_nixos
    ]
    ++ (with config.flake.modules.nixos; [
      desktop
      laptop
      tailscale
    ]);

    homeManagerModules =
      [ ]
      ++ (with config.flake.modules.homeManager; [
        desktop
      ]);
  };
}
