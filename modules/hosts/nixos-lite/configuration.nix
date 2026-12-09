{
  inputs,
  ...
}:
let
  hostName = "nixos-lite";
in
{
  flake = {
    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";
    modules.nixos."${hostName}" = {
      imports = with inputs.self.modules.nixos; [
        bootloader
        brightnessctl
        cli-tools-advanced
        mdns
        metrics
        remapcaps
        sops
        ssh
        system-desktop
        twingate
        wake-on-lan
        zach
        zach-auto-login
        zach-default-shell-nushell
      ];

      home-manager.users.zach = {
        imports = with inputs.self.modules.homeManager; [
          cli-tools-advanced
          remmina
          system-desktop
          zach
        ];
      };

    };
  };
}
