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
        };
        sops.secrets = {
          "microvm/agent-microvm/ssh-host-keys/ssh_host_ed25519_key" = { };
        };
      };

      "${hostName}" = {
        imports = with inputs.self.modules.nixos; [
          (inputs.self.factory.microvm "${hostName}" 1)
          claude-code
          cli-tools-ai-agent
          herdr-core
          ssh
          ai-agent
          zach
          system-minimal
        ];

        users.users."ai-agent" = {
          initialPassword = "password";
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

        home-manager.users.zach = {
          imports = with inputs.self.modules.homeManager; [
            system-minimal
            zach
          ];
        };
      };
    };
  };
}
