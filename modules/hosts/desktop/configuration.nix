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

        zach
        zach-auto-login
        zach-default-shell-nushell

        (inputs.self.factory.microvm-host "wlp8s0")
        agent-microvm-deployment
      ];

      sops.secrets = {
        "ssh-keys/ai-agent" = {
          owner = "zach";
          path = "/home/zach/.ssh/ai-agent";
        };
        "ssh-keys/ai-agent-wsl" = {
          owner = "zach";
          path = "/home/zach/.ssh/ai-agent-wsl";
        };
      };

      home-manager.users.zach = {
        imports = with inputs.self.modules.homeManager; [
          cli-tools-advanced
          herdr-desktop
          music-notation
          remmina
          system-desktop
          zach
        ];

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings = {
            "agent-microvm" = {
              HostName = "10.0.0.101";
              User = "ai-agent";
              IdentityFile = "~/.ssh/ai-agent";
            };
            "ww-agent-wsl" = {
              HostName = "192.168.10.81";
              User = "ai-agent-wsl";
              IdentityFile = "~/.ssh/ai-agent-wsl";
              Port = 2222;
            };
          };
        };
      };
    };
  };
}
