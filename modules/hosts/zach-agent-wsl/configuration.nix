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
    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";

    modules.nixos."${hostName}" = lib.mkMerge [
      (self.factory.ww-agent-wsl "${fullName}" "${agentGitEmail}")
      {
        imports = with inputs.self.modules.nixos; [
          gh-zach-ww-agent
          herdr-core
        ];

        users.users.ai-agent-wsl = {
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

    factory."ssh-connect-${hostName}" =
      owner:
      (inputs.self.factory.ssh-connect {
        inherit owner;
        connectionName = hostName;
        remoteHost = "192.168.10.81";
        remoteUser = "ai-agent-wsl";
        remotePort = 2222;
        useDefaultKey = false;
      });

  };
}
