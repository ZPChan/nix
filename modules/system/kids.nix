{ inputs, ... }:
{
  flake.modules.nixos.system-kids = {
    imports = with inputs.self.modules.nixos; [
      allowUnfree
      autogc
      autoUpgrade
      cinnamon
      blender
      firefox
      ghostty
      gimp
      libreoffice
      locale
      networkmanager
      noise-filtering
      printing
      sound
      system-minimal
    ];
  };
  flake.modules.homeManager.system-kids = {
    imports = with inputs.self.modules.homeManager; [
      allowUnfree
      system-minimal
      vinegar
    ];
  };
}
