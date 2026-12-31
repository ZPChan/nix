{
  self,
  lib,
  ...
}:
let
  username = "ai-agent-wsl";
in
{
  flake.modules = lib.mkMerge [
    (self.factory.user "${username}" false)
    {
      nixos."${username}" =
        { config, ... }:
        {
          sops.secrets."${username}/pw" = {
            sopsFile = ../secrets/secrets-ai-agent-wsl.yaml;
            neededForUsers = true;
          };
          users.users."${username}" = {
            linger = true;
            hashedPasswordFile = config.sops.secrets."${username}/pw".path;
          };
        };
    }
  ];
}
