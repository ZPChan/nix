{
  flake.modules.nixos = {
    git =
      { pkgs, ... }:
      {
        programs.git.enable = true;
        environment.systemPackages = with pkgs; [
          git
          gh
        ];
      };
    gh-ww-ai-agent = 
      { config, ...}:
      {
        sops.secrets."github/ww-ai-agent" = {
          owner = config.users.users.ai-agent.name;
          sopsFile = ../secrets/secrets-zach-agent-wsl.yaml;
        };
      };
  };

  flake.modules.homeManager = {
    git = 
    {
      programs.git = {
        enable = true;
        settings = {
          init.defaultBranch = "main";
          difftool.prompt = true;
          diff.tool = "nvimdiff";
          difftool."nvimdiff".cmd = "nvim -d \"$LOCAL\" \"$REMOTE\"";
        };
      };
    };
    git-cred-azure = 
      { pkgs, ...}:
      let
        azDevopsCredHelper = pkgs.writeShellScript "git-credential-azdevops" ''
          [ "$1" = get ] || exit 0
          token=$(${pkgs.azure-cli}/bin/az account get-access-token \
            --resource 499b84ac-1321-427f-aa17-267ca6975798 \
            --query accessToken -o tsv) || exit 1
          echo username=az
          echo "password=$token"
        '';
      in 
      {
        programs.git.settings.credential = {
          "https://waltersandwolf.visualstudio.com".helper = "${azDevopsCredHelper}";
        };
      };
    git-cred-github =
      { pkgs, ...}:
      {
        programs.git.settings.credential = {
          "https://github.com".helper = [
            ""
            "!${pkgs.gh}/bin/gh auth git-credential"
          ];
          "https://gist.github.com".helper = [
            ""
            "!${pkgs.gh}/bin/gh auth git-credential"
          ];
        };
      };
    git-cred-github-for-ai =
      { pkgs, ...}:
      {

      };
  };
}
