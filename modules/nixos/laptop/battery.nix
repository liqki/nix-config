{
  flake.modules.nixos.battery = {
    services.system76-scheduler.settings.cfsProfiles.enable = true;

    services.tlp = {
      enable = true;
      settings = {
        CPU_BOOST_ON_BAT = 0;
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        TLP_DEFAULT_MODE = "BAT";
        TLP_PERSISTENT_DEFAULT = 1;
        DEVICES_TO_DISABLE_ON_STARTUP = "bluetooth";
      };
    };

    services.power-profiles-daemon.enable = false;
    services.thermald.enable = true;
  };
}
