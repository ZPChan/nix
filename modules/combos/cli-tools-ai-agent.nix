{ inputs, ... }:
{
  flake.modules.nixos.cli-tools-ai-agent = {
    imports = with inputs.self.modules.nixos; [
      fzf
      git
      devenv
      zsh
    ];
  };
}

