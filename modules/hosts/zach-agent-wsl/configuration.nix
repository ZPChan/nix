{
  self,
  inputs,
  lib,
  ...
}:
let
  userName = "zach";
  fullName = "Zach Putman";
  agentGitEmail = "zputman-agent@waltersandwolf.com";
  hostName = "${userName}-agent-wsl";
in
{
  flake = {
    factory."ssh-connect-${hostName}" = owner: user: {
      module = {
        sops.secrets = {
          "ssh-keys/${user}" = {
            inherit owner;
            path = "/home/${owner}/.ssh/${user}";
          };
        };
        home-manager.users."${owner}".programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings = {
            "${hostName}" = {
              HostName = "192.168.10.81";
              User = user;
              IdentityFile = "~/.ssh/${user}";
            };
          };
        };
      };
    };

    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";

    modules.nixos."${hostName}" = lib.mkMerge [
      (self.factory.ww-agent-wsl "${fullName}" "${agentGitEmail}")
      {
        imports = with inputs.self.modules.nixos; [
          gh-zach-ww-agent
          herdr-core
        ];

        users.users.ai-agent-wsl = {
          linger = true;
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIYqFpUMwk7JlIMmggnDvK2H6i6WeWP2j5XLuBEYVq3e"
          ];
        };

        home-manager.users.ai-agent-wsl = {
          imports = with inputs.self.modules.homeManager; [
            gh-zach-ww-agent
          ];
        };
      }
    ];
  };
}
