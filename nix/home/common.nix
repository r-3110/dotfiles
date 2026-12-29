{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    # Programming Languages
    bun
    go
    jdk
    lua5_4
    maven
    ruby_3_4
    rustc
    cargo

    # CLI Tools
    luajitPackages.luarocks
    luajitPackages.luacheck
    gnumake
    awscli2
    atac
    bat
    delta
    eza
    fd
    ghq
    git
    git-open
    gws
    mergiraf
    worktrunk
    wtfutil
    jq
    lazydocker
    lazygit
    neovim
    ripgrep
    sheldon
    tmux
    uv
    yazi
    yq-go
    zellij
    jujutsu
    jjui
    ov
    treemd
    zsh
    nixfmt
    nixfmt-tree
    nix-output-monitor
    nixd
    nix-search-tv
    tree-sitter
    rtk
    rich-cli

    # Font
    hackgen-nf-font
  ];

  programs.home-manager.enable = true;

  programs.nix-search-tv = {
    enable = true;

    settings = {
      experimental = {
        render_docs_indexes = {
          home-manager-docs = "https://nix-community.github.io/home-manager/options.xhtml";
          nix-darwin-docs = "https://nix-darwin.github.io/nix-darwin/manual/index.html";
        };
      };
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings."*" = {
      addKeysToAgent = "yes";
      identityFile = "~/.ssh/id_ed25519";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      UseKeychain = "yes";
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;

    defaultCommand = "fd --type f --hidden --exclude .git";
    fileWidget.command = "fd --type f --hidden --exclude .git";
    changeDirWidget.command = "fd --type d --hidden --exclude .git";
  };

  programs.oh-my-posh = {
    enable = true;
    enableZshIntegration = true;
    configFile = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/oh-my-posh/config.yaml";
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    profileExtra = ''
      # Nix shell setup
      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      elif [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
        . "$HOME/.nix-profile/etc/profile.d/nix.sh"
      fi

      if command -v mise >/dev/null 2>&1; then
        eval "$(mise activate zsh)"
      fi

      if [ -f "$HOME/.zprofile.private" ]; then
        . "$HOME/.zprofile.private"
      fi
    '';

    envExtra = ''
      export XDG_CONFIG_HOME="$HOME/.config"

      export XDG_DATA_HOME="$HOME/.local/share"

      export MANPAGER=ov

      export EDITOR=nvim

      export ZENO_HOME="$HOME/.config/zeno"

      # masonを優先に
      export PATH="$HOME/.local/share/nvim/mason/bin/:$PATH"

      export PATH="$HOME/.cargo/bin:$PATH"
    '';

    shellAliases = {
      ls = "eza --color=always --long --git --icons=always";
      vim = "nvim";
      cl = "fnox x -- claude";
      co = "fnox x -- codex";
      ant = "fnox x -- agy";
    };

    initContent = ''
      # 鍵の読み込みは端末上の対話シェルで行い、成功した場合だけ環境変数を取り込む
      () {
        local keychain_env
        if [[ -o interactive && -t 0 && -t 1 && -t 2 && -f "$HOME/.ssh/id_ed25519" ]] &&
          command -v keychain >/dev/null 2>&1 &&
          keychain_env=$(keychain add --quiet --eval "$HOME/.ssh/id_ed25519"); then
          eval "$keychain_env"
        fi
      }

      # Herdr Tasksは導入済みで実行可能な場合だけPATHへ追加する
      () {
        local task_plugin_root
        if command -v herdr >/dev/null 2>&1 &&
          command -v jq >/dev/null 2>&1 &&
          task_plugin_root=$(herdr plugin list --plugin herdr-tasks --json 2>/dev/null |
            jq -er '.result.plugins[]? | select(.enabled == true) | .plugin_root // empty' 2>/dev/null) &&
          [[ -x "$task_plugin_root/bin/htask" ]] &&
          [[ ":$PATH:" != *":$task_plugin_root/bin:"* ]]; then
          export PATH="$task_plugin_root/bin:$PATH"
        fi
      }

      # Enable bash compatibility for some plugins
      # nixによりcompinitは読み込まれる
      # autoload bashcompinit && bashcompinit

      # Sheldon plugin manager (manages all zsh plugins)
      eval "$(sheldon source)"

      source $HOME/.zsh_functions
    '';
  };

  programs.gh = {
    enable = true;

    settings = {
      git_protocol = "ssh";
      prompt = "enabled";
      prefer_editor_prompt = "disabled";
      pager = "ov";
      color_labels = "enabled";
    };

    extensions = [
      pkgs.gh-dash
      pkgs.gh-stack
      pkgs.gh-notify
      pkgs.gh-markdown-preview
    ];
  };

  # Home directory
  home.file = {
    ".wezterm.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/wezterm/.wezterm.lua";
    ".zsh_functions".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/zsh/.zsh_functions";
    ".skk".source = pkgs.symlinkJoin {
      name = "skk-dicts";
      paths = builtins.filter (
        drv:
        !(builtins.elem (drv.pname or "") [
          "skk-jisyo-s"
          "skk-jisyo-m"
          "skk-jisyo-ml"
        ])
      ) (builtins.filter pkgs.lib.isDerivation (builtins.attrValues pkgs.skkDictionaries));
    };
    ".codex/AGENTS.md".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/agents/AGENTS.md";
    # antigravity-cliで使う
    ".gemini/GEMINI.md".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/agents/AGENTS.md";
    ".gemini/antigravity-cli/mcp_config.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/antigravity/mcp_config.json";
    ".claude/CLAUDE.md".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/agents/AGENTS.md";
    ".claude/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/claude/settings.json";
    ".claude/file-suggest.sh".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/claude/file-suggest.sh";
    ".claude/rules/personal".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/agents/claude-rules";
    # ".gemini/settings.json".source =
    #   config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/gemini/settings.json";
    # ".copilot/copilot-instructions.md".source =
    #   config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/agents/AGENTS.md";
    # ".copilot/lsp-config.json".source =
    #   config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/copilot/lsp-config.json";
    # ".copilot/mcp-config.json".source =
    #   config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/copilot/mcp-config.json";
  };

  # XDG Config files
  xdg.configFile = {
    "nvim/init.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/nvim/init.lua";
    "nvim/lua".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/nvim/lua";
    "nvim/snippet".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/nvim/snippet";

    "nvim/after".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/nvim/after";

    "git/config".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/git/.gitconfig";

    "git/attributes".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/git/.gitattributes";

    "git/ignore".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/git/.gitignore";

    "jj/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/jj/config.toml";

    "jjui/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/jjui/config.toml";

    "jjui/config.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/jjui/config.lua";

    "wezterm".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/wezterm";

    "wtf/config.yml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/wtf/config.yml";

    "herdr/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/herdr/config.toml";

    "herdr/plugins/config/layout/config-default.yaml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/herdr/config-default.yaml";

    "herdr/plugins/config/herdr-lazy/plugins.list".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/herdr-lazy/plugins.list";

    "hunk/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/hunk/config.toml";

    "octorus/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/octorus/config.toml";

    "tmux/tmux.conf".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/tmux/tmux.conf";

    "sheldon".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/sheldon";

    "yazi/keymap.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/yazi/keymap.toml";

    "yazi/package.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/yazi/package.toml";

    "yazi/yazi.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/yazi/yazi.toml";

    "mise".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/mise";

    "lazygit".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/lazygit";

    "gh-dash".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/gh-dash";

    "ov".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/ov";

    "zeno".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/zeno";

    "neovide".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/neovide";

    "ghostty".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/ghostty";

    "basalt".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/basalt";

    "fnox/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/.config/fnox/fnox.toml";
  };
}
