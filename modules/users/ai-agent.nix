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
  ];
}
