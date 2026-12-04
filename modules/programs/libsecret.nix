{
  flake.modules.nixos.libsecret =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        libsecret
      ];
    };
}

