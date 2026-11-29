{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  mcp = inputs.mcp-servers.lib;

  awsMcp = pkgs.writeShellApplication {
    name = "aws-mcp";
    runtimeInputs = [
      pkgs.awscli2
      pkgs.uv
    ];
    text = ''
      default_profile="''${AWS_PROFILE:-default}"
      profiles=("$default_profile")
      available_profiles=$(aws configure list-profiles)
      while IFS= read -r profile; do
        if [[ -n "$profile" && "$profile" != "$default_profile" ]]; then
          profiles+=("$profile")
        fi
      done <<< "$available_profiles"

      # 環境変数による一覧の上書きを避け、起動時に取得した一覧を使用する
      unset AWS_MCP_PROXY_PROFILES
      exec uvx mcp-proxy-for-aws@latest "$@" --profile "''${profiles[@]}"
    '';
  };

  baseConfig = {
    settings.servers = {
      markitdown-mcp = {
        type = "http";
        url = "http://127.0.0.1:8811/servers/markitdown-mcp/mcp";
      };

      chrome-devtools = {
        command = "npx";
        args = [
          "-y"
          "chrome-devtools-mcp@latest"
          "--slim"
          "--headless"
        ];
      };

      github = {
        enable = true;
        type = "http";
        url = "https://api.githubcopilot.com/mcp/";
        # Codexでは~/.codex/config.tomlのbearer_token_env_varを使用する
        bearer_token_env_var = "GITHUB_MCP_PAT";
        headers = {
          Authorization = "Bearer \${GITHUB_MCP_PAT}";
        };
      };

      aws-mcp = {
        command = lib.getExe awsMcp;
        args = [
          "https://aws-mcp.ap-northeast-1.api.aws/mcp"
          "--metadata"
          "AWS_REGION=ap-northeast-1"
        ];
      };

      deepwiki-mcp = {
        type = "http";
        url = "https://mcp.deepwiki.com/mcp";
      };

      context-mode = {
        command = "context-mode";
        args = [ "server" ];
      };

      # mcp-proxyで起動するmcp
      semgrep = {
        type = "http";
        url = "http://127.0.0.1:8811/servers/semgrep/mcp";
      };

      dbhub = {
        type = "http";
        url = "http://127.0.0.1:8811/servers/dbhub/mcp";
      };

      context7 = {
        type = "http";
        url = "https://mcp.context7.com/mcp";
      };

    };
  };

  # mcp-servers-nixの共有サーバー定義にはクライアント固有の項目も含まれる
  # CodexはurlからHTTP接続を判定し、有効化と認証にはCodex固有の項目名を使うため、
  # ここでCodexが対応していない項目だけを除去する
  codexServers = lib.mapAttrs (
    _: server:
    removeAttrs server [
      "type"
      "enable"
      "headers"
    ]
  ) baseConfig.settings.servers;

  claudeConfig = mcp.mkConfig pkgs {
    flavor = "claude-code";
    # context-modeはClaudeプラグインがMCPも登録するため、共有定義からは出力しない
    settings.servers =
      lib.recursiveUpdate (removeAttrs baseConfig.settings.servers [ "context-mode" ])
        {
          # 未指定ならdefaultプロファイルを使い、シェルにAWS_PROFILEがあればそれで上書きする
          aws-mcp.env.AWS_PROFILE = "\${AWS_PROFILE:-default}";
        };
  };

  opencodeConfig = mcp.mkConfig pkgs (
    pkgs.lib.recursiveUpdate baseConfig {
      flavor = "opencode";
      settings."$schema" = "https://opencode.ai/config.json";
    }
  );

  codexConfig = mcp.mkConfig pkgs {
    flavor = "codex";
    format = "toml";
    settings = {
      servers = lib.recursiveUpdate codexServers {
        context-mode.args = [
          "server"
          "--agent"
          "codex"
        ];
        github.enabled = true;
        # プロファイル一覧はラッパーが取得し、通常使うプロファイルだけシェルから転送する
        aws-mcp.env_vars = [ "AWS_PROFILE" ];
        markitdown-mcp.enabled = false;
        chrome-devtools.enabled = false;
        dbhub.enabled = false;
      };
      features = {
        plugin_hooks = true;
        hooks = true;
      };
      # keyはmanifest.jsonのnameに対応する
      marketplaces = {
        sisyphuslabs = {
          source_type = "git";
          source = "https://github.com/code-yeongyu/lazycodex.git";
        };
        context-mode = {
          source_type = "git";
          source = "https://github.com/mksglu/context-mode.git";
        };
      };
    };
  };

in
{
  imports = [
    inputs.mcp-servers.homeManagerModules.default
  ];

  programs.mcp.enable = true;

  xdg.configFile = {
    "opencode/opencode.json".source = builtins.toPath opencodeConfig;
  };

  # readonlyだとclaudeが起動しないめ、symlinkではなく書き込み可能なコピーを置く
  home.activation.claude = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run install -m 600 ${claudeConfig} $HOME/.claude.json
  '';

  # codexもconfig.tomlへ書き込むため、symlinkではなくコピーする
  # 旧世代のsymlinkが残っているとcpがsrc/dest同一と判定して空振りするため、rmしてからinstallする
  home.activation.codex = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p $HOME/.codex
    run rm -f $HOME/.codex/config.toml
    run install -m 600 ${codexConfig} $HOME/.codex/config.toml
  '';
}
