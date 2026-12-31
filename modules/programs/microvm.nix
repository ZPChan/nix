{ inputs, lib, ... }:
let
  gateway = "10.0.0.1";
  dns = "9.9.9.9";
in
{
  flake-file.inputs = {
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.factory.microvm =
    name: index:
    let
      mac = "00:00:00:00:00:0${lib.toHexString index}";
      ip4 = "10.0.0.${toString (index + 100)}";
    in
    {
      inherit
        mac
        ip4
        ;

      module = {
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
            {
              source = "/run/secrets/microvm/${name}";
              mountPoint = "/run/secrets";
              tag = "secrets";
              proto = "virtiofs";
            }
          ];
          hypervisor = "cloud-hypervisor";
          interfaces = [
            {
              id = "vm-${toString index}";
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

        networking.useDHCP = false;

        systemd.network = {
          enable = true;
          networks."11-microvm" = {
            matchConfig.MACAddress = mac;
            address = [ "${ip4}/24" ];
            gateway = [ gateway ];
            dns = [ dns ];
          };
        };
      };
    };

  flake.factory.microvm-host = upstreamInterface: {
    inherit gateway;
    module = {
      imports = [
        inputs.microvm.nixosModules.host
      ];

      networking.nat = {
        enable = true;
        internalInterfaces = [ "microvm" ];
        externalInterface = upstreamInterface;
      };

      systemd.network = {
        enable = true;
        wait-online.enable = false;
        netdevs."10-microvm".netdevConfig = {
          Kind = "bridge";
          Name = "microvm";
        };
        networks = {
          "10-microvm" = {
            matchConfig.Name = "microvm";
            address = [ "${gateway}/24" ];
          };
          "11-microvm" = {
            matchConfig.Name = "vm-*";
            networkConfig.Bridge = "microvm";
          };
        };
      };
    };
  };
}
