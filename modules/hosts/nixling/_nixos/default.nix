let
  hostJson = builtins.fromJSON (builtins.readFile ../host.tf.json);
in
{
  imports = [
    # ./disko.nix
    ./proxmox.nix
  ];

  # TODO: remove disko and facter after testing
  # TODO: update to grub and seabios

  # hardware.facter.reportPath = ./facter.json;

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
    nameservers = [
      hostJson.gateway
      "1.1.1.1"
    ];
  };

  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.05";
}
