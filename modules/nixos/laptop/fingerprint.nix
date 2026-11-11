{
  flake.modules.nixos.fingerprint = {
    services.fprintd.enable = true;

    # disable fingerprint auth for sddm as it doesn't unlock kwallet
    security.pam.services.login.fprintAuth = false;
  };
}
