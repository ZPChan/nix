{
  inputs,
  ...
}:
let
  hostName = "timberlane-server";
in
{
  flake = {
    nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "${hostName}";
    modules.nixos."${hostName}" = {
      imports = with inputs.self.modules.nixos; [
        adguardhome
        autoUpgrade-allowReboot
        bootloader
        cli-tools-basic
        mdns
        podman
        ssh
        system-minimal
        telegram-notify-start
        twingate-quaint-starling
        twingate-hallowed-marten
        wifi
        zach
        zach-default-shell-zsh
      ];
    };
  };
}
