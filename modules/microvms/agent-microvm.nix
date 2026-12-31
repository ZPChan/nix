{
  self,
  inputs,
  lib,
  ...
}:
let
  hostName = "agent-microvm";
  microvm = inputs.self.factory.microvm "${hostName}" 1;
  t3code-server = inputs.self.factory.t3code-server "ai-agent";
in
{
  flake = {
    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";

    modules.nixos = {
      "${hostName}" = {
        imports = with inputs.self.modules.nixos; [
          microvm.module
          claude-code
          cli-tools-ai-agent
          ssh
          ai-agent
          zach
          system-minimal
          t3code-server.module
        ];

        microvm.mem = 1024;

        home-manager.users.ai-agent = {
          imports = with inputs.self.modules.homeManager; [
            allowUnfree
            claude-code
            system-minimal
            ai-agent
          ];

          programs.git.settings.user = {
            name = "Zach Putman (AI Agent)";
            email = "23585500+ZPChan@users.noreply.github.com";
          };
        };

        home-manager.users.zach = {
          imports = with inputs.self.modules.homeManager; [
            system-minimal
            zach
          ];
        };
      };
    };

    factory."${hostName}-deployment" =
      {
        owner,
        autostart ? false,
      }:
      {
        module = {
          imports = [
            (inputs.self.factory.ssh-connect {
              inherit owner;
              connectionName = hostName;
              remoteHost = microvm.ip4;
              remoteUser = "ai-agent";
              useDefaultKey = false;
            }).module
          ];
          microvm = lib.mkMerge [
            {
              vms.${hostName} = {
                flake = self;
              };
            }
            (lib.mkIf autostart {
              autostart = [
                hostName
              ];
            })
          ];

          sops.secrets = {
            "microvm/agent-microvm/ssh-host-keys/ssh_host_ed25519_key" = { };
          };

          networking.nat = {
            forwardPorts = [
              {
                proto = "tcp";
                sourcePort = t3code-server.port;
                destination = "${microvm.ip4}:3773";
              }
            ];
          };
        };
      };
  };
}
