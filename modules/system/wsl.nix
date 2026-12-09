{ inputs, ... }:
{
  flake.modules.nixos.system-wsl = {
    imports = with inputs.self.modules.nixos; [
      allowUnfree
      system-simple
      wsl
    ];
  };
  flake.modules.homeManager.system-wsl = {
    imports = with inputs.self.modules.homeManager; [
      allowUnfree
      system-simple
    ];
  };
}
