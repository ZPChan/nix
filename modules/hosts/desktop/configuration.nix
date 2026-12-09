{
  inputs,
  ...
}:
let
  hostName = "desktop";
in
{
  flake = {
    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";

    modules.nixos."${hostName}" = {

      microvm.autostart = [
        "agent-microvm"
      ];

      imports = with inputs.self.modules.nixos; [
        system-desktop

        bootloader
        brightnessctl
        can-wake-on-wlan
        clamav
        cli-tools-advanced
        mdns
        metrics
        nextcloud
        remapcaps
        sops
        ssh
        twingate

        zach
        zach-auto-login
        zach-default-shell-nushell

        (inputs.self.factory.microvm-host "wlp9s0")
        agent-microvm-deployment
      ];

      home-manager.users.zach = {
        imports = with inputs.self.modules.homeManager; [
          cli-tools-advanced
          herdr-desktop
          music-notation
          remmina
          system-desktop
          zach
        ];
      };
    };
  };
}
