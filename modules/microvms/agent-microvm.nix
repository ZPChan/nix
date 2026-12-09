{
  self,
  inputs,
  ...
}:
let
  hostName = "agent-microvm";
in
{
  flake = {
    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";

    modules.nixos = {
      "${hostName}-deployment" = {
        microvm.vms.${hostName} = {
          flake = self;
          updateFlake = "github:ZPChan/nix";
        };
      };

      "${hostName}" = {
        imports = with inputs.self.modules.nixos; [
          (inputs.self.factory.microvm 1)
          claude-code
          cli-tools-ai-agent
          herdr-core
          ssh
          ai-agent
          system-minimal
        ];

        users.users."ai-agent" = {
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuPWN2PbnJpg2EpELI3sgjhbDZkquXSpOL2YsNQK6jx "
          ];
        };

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
      };
    };
  };
}

