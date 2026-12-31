{ inputs, ... }:
{
  flake.modules.nixos.system-desktop = {
    imports = with inputs.self.modules.nixos; [
      allowUnfree
      bluetooth
      displaymanager
      ghostty
      gnome-keyring
      hyprland-caelestia
      libreoffice
      networkmanager
      noise-filtering
      printing
      slack
      sound
      system-simple
      thunderbird
      xserver
      zen
    ];
  };
  flake.modules.homeManager.system-desktop = {
    imports = with inputs.self.modules.homeManager; [
      allowUnfree
      ghostty
      hyprland-caelestia
      system-simple
    ];
  };
}
