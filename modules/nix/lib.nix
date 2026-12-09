{
  inputs,
  lib,
  ...
}:
let
  mkNixos = system: name: {
    ${name} = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        {
          networking.hostName = "${name}";
          nixpkgs.hostPlatform = lib.mkDefault system;
        }
        inputs.self.modules.nixos.${name}
        inputs.home-manager.nixosModules.default
      ];
    };
  };

  mkNixosStable = system: name: {
    ${name} = inputs.nixpkgs-stable.lib.nixosSystem {
      modules = [
        {
          networking.hostName = "${name}";
          nixpkgs.hostPlatform = lib.mkDefault system;
        }
        inputs.self.modules.nixos.${name}
        inputs.home-manager.nixosModules.default
      ];
    };
  };
in
{
  options.flake.lib = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = { };
  };

  config.flake.lib = {
    inherit mkNixos mkNixosStable;
  };
}
