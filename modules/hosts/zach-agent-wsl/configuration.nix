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
  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";

  flake.modules.nixos."${hostName}" = lib.mkMerge [
    (self.factory.ww-agent-wsl "${fullName}" "${agentGitEmail}")
    {
      networking.hostName = "${hostName}";

      imports = with inputs.self.modules.nixos; [
        gh-zach-ww-agent
        zach
      ];

      users.users.zach.uid = 1001;

      home-manager.users.ai-agent = {
        imports = with inputs.self.modules.homeManager; [
          gh-zach-ww-agent
        ];
      };
    }
  ];
}
