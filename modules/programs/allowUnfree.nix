{
  flake.modules.nixos.allowUnfree = {
    nixpkgs.config.allowUnfree = true;
  };

  flake.modules.homeManager.allowUnfree = {
    nixpkgs.config.allowUnfree = true;
  };
}

