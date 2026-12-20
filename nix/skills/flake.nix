{
  description = "Agent Skills";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    agent-skills.url = "github:Kyure-A/agent-skills-nix";
    archify = {
      url = "github:tt-a1i/archify";
      flake = false;
    };
    yomiyasu = {
      url = "github:nanaism/yomiyasu";
      flake = false;
    };
    vercel-skills = {
      url = "github:vercel-labs/skills";
      flake = false;
    };
    semgrep-skills = {
      url = "github:semgrep/skills";
      flake = false;
    };
    chrome-devtools-mcp = {
      url = "github:ChromeDevTools/chrome-devtools-mcp";
      flake = false;
    };
    github-awesome-copilot-skills = {
      url = "github:github/awesome-copilot";
      flake = false;
    };
    gh-stack = {
      url = "github:github/gh-stack";
      flake = false;
    };
    mizchi = {
      url = "github:mizchi/skills";
      flake = false;
    };
    mattpocock = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    humanlayer = {
      url = "github:humanlayer/skills";
      flake = false;
    };
    tuicr = {
      url = "github:agavra/tuicr";
      flake = false;
    };
    herdr = {
      url = "github:ogulcancelik/herdr";
      flake = false;
    };
    herdr-tasks = {
      url = "github:husniadil/herdr-tasks";
      flake = false;
    };
    hunk = {
      url = "github:modem-dev/hunk";
      flake = false;
    };
    agent-desktop = {
      url = "github:vercel-labs/agent-desktop";
      flake = false;
    };
    agent-slack = {
      url = "github:stablyai/agent-slack";
      flake = false;
    };
    ayghri = {
      url = "github:ayghri/i-have-adhd";
      flake = false;
    };
    my-skills = {
      url = "path:.";
      flake = false;
    };
  };

  outputs =
    inputs@{ self, ... }:
    {
      homeManagerModules.default =
        { ... }@args:
        import ./default.nix (
          args
          // {
            inherit (inputs)
              agent-skills
              archify
              yomiyasu
              vercel-skills
              semgrep-skills
              chrome-devtools-mcp
              github-awesome-copilot-skills
              ayghri
              gh-stack
              mizchi
              mattpocock
              humanlayer
              tuicr
              herdr
              herdr-tasks
              hunk
              agent-desktop
              agent-slack
              my-skills
              ;
          }
        );
    };
}
