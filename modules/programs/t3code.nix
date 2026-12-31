let
  port = 3773;
in
{
  flake.factory.t3code-server = user: {
    inherit port;
    module = {
      networking.firewall.allowedTCPPorts = [ port ];
      home-manager.users."${user}".programs.t3code = {
        enable = true;
        server = {
          enable = true;
          extraArgs = [
            "--lan"
          ];
        };
      };
    };
  };

  flake.modules.homeManager.t3code = {
    programs.t3code = {
      enable = true;
    };
  };
}
