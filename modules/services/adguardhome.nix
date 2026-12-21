{
  flake.modules.nixos.adguardhome = {
    services.adguardhome = {
      enable = true;
      settings = {
        http.address = "192.168.1.85:3000";
        dns = {
          bind_hosts = [
            "192.168.1.85"
          ];
          port = 53;
        };
      };
    };
    networking.firewall = {
      allowedTCPPorts = [
        53
        3000
      ];
      allowedUDPPorts = [
        53
      ];
    };
  };
}
