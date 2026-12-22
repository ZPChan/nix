{
  flake.modules.nixos.gh-zach-ww-agent =
    { pkgs, ... }:
    let
      appId = "6064562";
      installationId = "189159260";
      keyFile = "/run/secrets/github/ww-ai-agent";
      repositories = [ "excel-addins" ];

      requestBody = builtins.toJSON { inherit repositories; };

      githubAppTokenRefresh = pkgs.writeShellApplication {
        name = "github-app-token-refresh";
        runtimeInputs = with pkgs; [
          openssl
          curl
          jq
          coreutils
        ];
        text = ''
          key=${keyFile}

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

          dest="home/ai-agent-wsl/.cache/github-app"
          install -d -m 700 -o ai-agent-wsl -g users "$dest"
          tmp=$(mktemp "$dest/.token.XXXXXX")
          jq -r '.token' <<<"$response" >"$tmp"
          chown ai-agent-wsl:users "$tmp"; chmod 600 "$tmp"
          mv -f "$tmp" "$dest/token"

          echo "GitHub token refreshed for: $(jq -r '[.repositories[].name] | join(", ")' <<<"$response")"
          echo "Expires: $(jq -r '.expires_at' <<<"$response")"
        '';
      };
    in
    {
      sops.secrets."github/ww-ai-agent" = {
        sopsFile = ../secrets/secrets-zach-agent-wsl.yaml;
      };

      systemd.services.github-app-token-refresh = {
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${githubAppTokenRefresh}/bin/github-app-token-refresh";
        };
      };
      systemd.timers.github-app-token-refresh = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnBootSec = "15s";
          OnUnitActiveSec = "45min";
          Persistent = true;
        };
      };
    };

  flake.modules.homeManager.gh-zach-ww-agent =
    { pkgs, ... }:
    let
      ghWithAppToken =
        (pkgs.symlinkJoin {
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
        })
        // {
          inherit (pkgs.gh) version meta;
        };
    in
    {
      programs.gh.package = ghWithAppToken;
    };
}
