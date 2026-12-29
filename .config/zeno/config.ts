import { defineConfig } from "@yuki-yano/zeno";

const waitingAgents = [
  ".result.snapshot as $s",
  "| ($s.workspaces | map({key: .workspace_id, value: .label}) | from_entries) as $names",
  '| [$s.agents[] | select(.agent_status == "blocked")]',
  '| if length == 0 then "No agents waiting" | halt_error(1)',
  '  else .[] | [.pane_id, ($names[.workspace_id] // .workspace_id), (.name // .agent)] | join("  ") end',
].join(" ");

export default defineConfig(() => ({
  snippets: [
    {
      name: "open dashboard",
      keyword: "hdb",
      snippet: "wtfutil",
    },
    {
      name: "focus a Herdr agent waiting for input",
      keyword: "hwait",
      snippet: [
        "(set -o pipefail;",
        "agents=$(herdr api snapshot | jq -r '" + waitingAgents + "')",
        "&& choice=$(printf '%s\\n' \"$agents\" | fzf --prompt='Herdr: ' --height=40% --reverse)",
        '&& herdr agent focus "${choice%% *}")',
      ].join(" "),
    },
    {
      name: "list ready tasks across all projects",
      keyword: "hready",
      snippet: "htask list --ready --all-projects",
    },
    {
      name: "list dotfiles secrets",
      keyword: "dfs",
      snippet: `fnox tui --config ~/dotfiles/.config/fnox/fnox.toml`,
    },
    {
      name: "start MCP proxy",
      keyword: "mcp",
      snippet:
        "uvx mcp-proxy --pass-environment --port 8811 --named-server-config ~/dotfiles/.config/mcp-proxy/servers.json",
    },
    {
      name: "open file with nvim",
      keyword: "NV",
      snippet: 'nvim "$(fzf)"',
    },
    {
      name: "paste open with nvim on mac",
      keyword: "NP",
      snippet: "pbpaste | nvim -",
    },
    {
      name: "paste open with nvim on WSL",
      keyword: "NPW",
      snippet:
        'powershell.exe -NoProfile -Command "[Console]::OutputEncoding=[System.Text.Encoding]::UTF8; Get-Clipboard" | nvim -',
    },
    {
      name: "rg + fzf + bat preview",
      keyword: "RFB",
      snippet:
        "rg --line-number --no-heading --color=always '' | fzf --ansi --delimiter : --preview 'bat --style=numbers --color=always {1} --highlight-line {2}' --bind 'enter:execute(nvim {1} +{2})'",
    },
    {
      name: "docker compose",
      keyword: "DC",
      snippet: "docker compose",
    },
    {
      name: "git status",
      keyword: "gs",
      snippet: "git status --short --branch",
    },
    {
      name: "git log",
      keyword: "gl",
      snippet: "git log --oneline --graph --decorate",
    },
    {
      name: "git remote prune",
      keyword: "grp",
      snippet: "git remote prune origin",
    },
    {
      name: "ghq jump",
      keyword: "gcd",
      snippet: "cd `ghq list --full-path | roots | fzf`",
    },
    {
      name: "cd gitroot",
      keyword: "cdg",
      snippet: "cd-gitroot",
    },
    {
      name: "lazygit",
      keyword: "lg",
      snippet: "lazygit",
    },
    {
      name: "jjui",
      keyword: "lj",
      snippet: "jjui",
    },
    {
      name: "branch",
      keyword: "B",
      snippet: "git symbolic-ref --short HEAD",
      context: { lbuffer: "^git\\s+checkout\\s+" },
      evaluate: true,
    },
    {
      name: "cd there",
      keyword: "CD",
      snippet: "&& cd $_",
      context: { lbuffer: ".+\\s" },
    },
    {
      name: "copy by mac",
      keyword: "CC",
      snippet: "| pbcopy",
      context: { lbuffer: ".+\\s" },
    },
    {
      name: "grep",
      keyword: "G",
      snippet: "| grep",
      context: { lbuffer: ".+\\s" },
    },
    {
      name: "fzf",
      keyword: "F",
      snippet: "| fzf",
      context: { lbuffer: ".+\\s" },
    },
    {
      name: "null",
      keyword: "null",
      snippet: ">/dev/null 2>&1",
      context: { lbuffer: ".+\\s" },
    },
    {
      name: "ov-exec",
      keyword: "OVE",
      snippet: "ov --follow-all --exec --",
    },
  ],
  completions: [
    {
      name: "aws cli completer",
      patterns: ["^\\s*aws(?:$|\\s.*)$"],
      sourceCommand:
        'COMP_LINE="${LBUFFER}${RBUFFER}" COMP_POINT=${#LBUFFER} aws_completer 2>/dev/null',
      options: {
        "--prompt": "'aws > '",
      },
    },
  ],
}));
