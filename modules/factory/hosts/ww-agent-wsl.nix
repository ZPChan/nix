{
  inputs,
  ...
}:
let
  username = "ai-agent-wsl";
  t3code-server = inputs.self.factory.t3code-server username;
in
{
  flake.factory.ww-agent-wsl = agentName: agentEmail: {

    wsl.defaultUser = username;

    imports = with inputs.self.modules.nixos; [
      autoUpgrade
      claude-code
      cli-tools-advanced
      system-wsl
      azure-cli
      nix-ld
      "${username}"
      t3code-server.module
      ssh-wsl
    ];

    users.users."${username}" = {
      extraGroups = [
        "wheel"
      ];
    };

    home-manager.users."${username}" = {
      imports = with inputs.self.modules.homeManager; [
        claude-code
        cli-tools-advanced
        system-wsl
        "${username}"
        git-cred-azure
      ];

      programs.git.settings.user = {
        name = "${agentName} (AI Agent)";
        email = "${agentEmail}";
      };
    };
  };
}
