{
  flake.modules.nixos.gh-ww-ai-agent = 
    { config, ...}:
    {
      sops.secrets."github/ww-ai-agent" = {
        owner = config.users.users.ai-agent.name;
        sopsFile = ../secrets/secrets-zach-agent-wsl.yaml;
      };
    };

  flake.modules.homeManager.gh-ww-ai-agent = 
    { pkgs, ...}:
      let
        appId = "6064562";
        installationId = "189159260";
        keyFile = "/run/secrets/github/ww-ai-agent";
        repositories = [ "excel-addins" ];

        requestBody = builtins.toJSON { inherit repositories; };

        githubAppToken = pkgs.writeShellApplication {
          name = "github-app-token";
          runtimeInputs = [ pkgs.openssl pkgs.curl pkgs.jq pkgs.coreutils ];
          text = ''
            key=${keyFile}
            out="$HOME/.cache/github-app/token"

            b64url() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }

            now=$(date +%s)
            header=$(printf '%s' '{"alg":"RS256","typ":"JWT"}' | b64url)
            payload=$(printf '{"iat":%d,"exp":%d,"iss":"%s"}' "$((now - 60))" "$((now + 540))" "${appId}" | b64url)
            signature=$(printf '%s.%s' "$header" "$payload" | openssl dgst -sha256 -sign "$key" -binary | b64url)

            if ! response=$(curl --fail-with-body --silent --show-error -X POST \
                -H "Authorization: Bearer $header.$payload.$signature" \
                -H "Accept: application/vnd.github+json" \
                -H "X-GitHub-Api-Version: 2022-11-28" \
                -d '${requestBody}' \
                "https://api.github.com/app/installations/${installationId}/access_tokens"); then
              echo "GitHub refused the token request: $response" >&2
              exit 1
            fi

            umask 077
            mkdir -p "$(dirname "$out")"
            tmp=$(mktemp "$out.XXXXXX")
            jq -r '.token' <<<"$response" >"$tmp"
            mv "$tmp" "$out"

            echo "GitHub token refreshed for: $(jq -r '[.repositories[].name] | join(", ")' <<<"$response")"
            echo "Expires: $(jq -r '.expires_at' <<<"$response")"
          '';
        };

        # gh (and git, via `gh auth git-credential`) picks up the cached token.
        ghWithAppToken = (pkgs.symlinkJoin {
          name = "gh-with-app-token-${pkgs.gh.version}";
          paths = [ pkgs.gh ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/gh --run '
              f="$HOME/.cache/github-app/token"
              if [ -s "$f" ] && [ -n "$(find "$f" -mmin -55 2>/dev/null)" ]; then
                GH_TOKEN="$(cat "$f")"; export GH_TOKEN
              fi'
          '';
        }) // { inherit (pkgs.gh) version meta; };
      in
    {
      home.packages = [ githubAppToken ];
      programs.gh.package = ghWithAppToken;
    };
}

