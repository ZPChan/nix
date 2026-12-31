{
  inputs,
  ...
}:
let
  hostName = "desktop";
  microvm-host = inputs.self.factory.microvm-host "wlp8s0";
in
{
  flake = {
    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";

    modules.nixos."${hostName}" = {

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

        zach
        zach-auto-login
        zach-default-shell-nushell

        microvm-host.module
        (inputs.self.factory.agent-microvm-deployment {
          owner = "zach";
          autostart = true;
        }).module
        (inputs.self.factory.ssh-connect-zach-agent-wsl "zach").module
      ];

      home-manager.users.zach = {
        imports = with inputs.self.modules.homeManager; [
          cli-tools-advanced
          music-notation
          remmina
          system-desktop
          t3code
          zach
        ];
      };
    };
  };
}
