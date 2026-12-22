{
  self,
  lib,
  ...
}:
let
  username = "ai-agent";
in
{
  flake.modules = lib.mkMerge [
    (self.factory.user "${username}" false)
    {
      nixos."${username}" = {
        users.users."${username}" = {
          linger = true;
          initialPassword = "password";
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHhIAmNmiKeD3PELKxvCUnkiSB0zqk0a2vDZiaAPJRAJ zach@desktop"
          ];
        };
      };
      homeManager."${username}" = {
        programs.git.settings.user = {
          name = "Zach Putman (AI Agent)";
          email = "23585500+ZPChan@users.noreply.github.com";
        };
      };
    }
  ];
}
