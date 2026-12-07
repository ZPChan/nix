{
  inputs,
  ...
}:
{
  config.flake.factory.ww-agent-wsl = agentName: agentEmail: {

    wsl.defaultUser = "ai-agent";

    imports = with inputs.self.modules.nixos; [
      autoUpgrade-allowReboot
      claude-code
      cli-tools-advanced
      system-wsl
      azure-cli
      nix-ld
      ai-agent
      ai-agent-default-shell-zsh
      ssh-wsl
    ];

    users.users.ai-agent = {
      extraGroups = [
        "wheel"
      ];
    };

    home-manager.users.ai-agent = {
      imports = with inputs.self.modules.homeManager; [
        claude-code
        cli-tools-advanced
        system-wsl
        ai-agent
        git-cred-azure
      ];

      programs.git.settings.user = {
        name = "${agentName} (AI Agent)";
        email = "${agentEmail}";
      };
    };
  };
}
