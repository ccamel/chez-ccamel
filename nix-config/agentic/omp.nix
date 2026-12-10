{ pkgs }:
let
  extensions = import ./omp-extensions.nix;
in
{
  extensions = map (extension: "${extension.package { inherit pkgs; }}") extensions;
  symbolPreset = "nerd";
  statusLine.preset = "nerd";
  statusLine.separator = "powerline-thin";
  theme.dark = "dark-tundra";
  setupVersion = 2;
  modelRoles = {
    advisor = "openai-codex/gpt-5.6-sol:xhigh";
    designer = "openai-codex/gpt-5.6-terra:max";
    smol = "openai-codex/gpt-5.6-luna:max";
    task = "openai-codex/gpt-5.6-terra:max";
    plan = "openai-codex/gpt-5.6-sol:xhigh";
    vision = "openai-codex/gpt-5.6-terra:xhigh";
    commit = "openai-codex/gpt-5.6-terra:high";
    tiny = "openai-codex/gpt-5.6-luna:max";
    slow = "openai-codex/gpt-5.6-sol:xhigh";
    default = "openai-codex/gpt-5.6-terra:high";
  };
  terminal.showProgress = true;
  codexResets.autoRedeemWeekly = "no";
  display = {
    smoothStreaming = true;
    shimmer = "classic";
    showTokenUsage = true;
  };
  composer.shape = "box";
  task.agentModelOverrides = {
    "code-architect" = "openai-codex/gpt-5.6-sol";
    "code-explorer" = "openai-codex/gpt-5.6-luna";
    "code-reviewer" = "openai-codex/gpt-5.6-sol";
  };
  dev.autoqaConsent = "denied";
  github.enabled = true;
  systemPromptSwitch.promptOnStartup = false;
}
