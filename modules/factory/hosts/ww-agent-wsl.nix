{
  inputs,
  ...
}:
{
  flake.factory.ww-agent-wsl = agentName: agentEmail: {

    wsl.defaultUser = "ai-agent-wsl";

    imports = with inputs.self.modules.nixos; [
      autoUpgrade
      claude-code
      cli-tools-advanced
      system-wsl
      azure-cli
      nix-ld
      ai-agent-wsl
      ai-agent-wsl-default-shell-zsh
      ssh-wsl
    ];

    users.users.ai-agent-wsl = {
      extraGroups = [
        "wheel"
      ];
    };

    home-manager.users.ai-agent-wsl = {
      imports = with inputs.self.modules.homeManager; [
        claude-code
        cli-tools-advanced
        system-wsl
        ai-agent-wsl
        git-cred-azure
      ];

      programs.git.settings.user = {
        name = "${agentName} (AI Agent)";
        email = "${agentEmail}";
      };
    };
  };
}
