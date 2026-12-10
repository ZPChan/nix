{ inputs, lib, ...}:
{
  flake-file.inputs = {
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.factory.microvm = name: index:
    let
      hexIndex = lib.toHexString index;
      mac = "00:00:00:00:00:0${hexIndex}";
    in
    {
      imports = [
        inputs.microvm.nixosModules.microvm
      ];

      services.openssh.hostKeys = [
        {
          path = "/etc/ssh/host-keys/ssh_host_ed25519_key";
          type = "ed25519";
        }
      ];

      microvm = {
        writableStoreOverlay = "/nix/.rw-store";
        shares = [
          {
            source = "/nix/store";
            mountPoint = "/nix/.ro-store";
            tag = "ro-store";
            proto = "virtiofs";
          }
          {
            source = "/run/secrets/microvm/${name}/ssh-host-keys";
            mountPoint = "/etc/ssh/host-keys";
            tag = "ssh-keys";
            proto = "virtiofs";
          }
        ];
        hypervisor = "cloud-hypervisor";
        interfaces = [
          {
            id = "vm${toString index}";
            type = "tap";
            inherit mac;
          }
        ];
        socket = "control.socket";
        vsock = {
          cid = index + 2;
          ssh.enable = true;
        };
      };

      systemd.network = {
        enable = true;
        networks."10-eth" = {
          matchConfig.MACAddress = mac;
          address = [
            "10.0.0.${toString index}/32"
            "fec0::${lib.toHexString index}/128"
          ];
          routes = [
            {
              Destination = "10.0.0.0/32";
              GatewayOnLink = true;
            }
            {
              Destination = "0.0.0.0/0";
              Gateway = "10.0.0.0";
              GatewayOnLink = true;
            }
            {
              Destination = "::/0";
              Gateway = "fec0::";
              GatewayOnLink = true;
            }
          ];
          networkConfig = {
            DNS = [
              "9.9.9.9"
              "149.112.112.112"
              "2620:fe::fe"
              "2620:fe::9"
            ];
          };
        };
      };
    };

  flake.factory.microvm-host = upstreamInterface:
    let
      maxVMs = 15;
    in
    {
      imports = [
        inputs.microvm.nixosModules.host
      ];

      networking.nat = {
        enable = true;
        internalIPs = [ "10.0.0.0/24" ];
        externalInterface = upstreamInterface;
      };
      systemd.network = {
        enable = true;
        wait-online.enable = false;
        networks = builtins.listToAttrs (
          map (index: {
            name = "30-vm${toString index}";
            value = {
              matchConfig.Name = "vm${toString index}";
              address = [
                "10.0.0.0/32"
                "fec0::/128"
              ];
              routes = [
                { Destination = "10.0.0.${toString index}/32"; }
                { Destination = "fec0::${lib.toHexString index}/128"; }
              ];
              networkConfig = {
                IPv4Forwarding = true;
                IPv6Forwarding = true;
              };
            };
          }) (lib.genList (i: i + 1) maxVMs)
        );
      };
    };
}


