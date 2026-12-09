{ inputs, ... }:
{
  flake.modules.nixos.system-minimal = {

    imports = with inputs.self.modules.nixos; [
      locale
      sops-nix
    ];

    system.stateVersion = "26.05";

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      trusted-users = [
        "root"
        "@wheel"
      ];
    };
  };

  flake.modules.homeManager.system-minimal = {
    home.stateVersion = "26.05";
  };
}
