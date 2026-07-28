let
  hostJson = builtins.fromJSON (builtins.readFile ../host.tf.json);
in
{
  imports = [
    ./disko.nix
  ];

  hardware.facter.reportPath = ./facter.json;

  networking = {
    interfaces.eth0 = {
      ipv4.addresses = [
        {
          address = hostJson.ipv4;
          prefixLength = 24;
        }
      ];
    };
    defaultGateway = {
      address = hostJson.gateway;
      interface = "eth0";
    };
  };

  security.sudo.wheelNeedsPassword = false;

  # qemu guest agent for better integration with the proxmox host
  services.qemuGuest.enable = true;

  system.stateVersion = "26.05";
}
