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
        ];

        home-manager.users.ai-agent-wsl = {
          imports = with inputs.self.modules.homeManager; [
            gh-zach-ww-agent
          ];
        };
      }
    ];
  };
}
