[
  {
    package = { codex, ... }: codex;
    readmeGroup = "Coding agents";
    documentation = {
      name = "Codex";
      description = "OpenAI coding agent.";
      url = "https://openai.com/codex/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.claude-code;
    readmeGroup = "Coding agents";
    documentation = {
      name = "Claude Code";
      description = "Anthropic's agentic coding CLI.";
      url = "https://docs.anthropic.com/en/docs/claude-code/overview";
      visibility = "public";
    };
  }
  {
    package = { antigravityCli, ... }: antigravityCli;
    readmeGroup = "Coding agents";
    documentation = {
      name = "Antigravity CLI";
      description = "Google's terminal-native agentic coding CLI.";
      url = "https://antigravity.google/product/antigravity-cli";
      visibility = "public";
    };
  }
  {
    package = { githubCopilotCli, ... }: githubCopilotCli;
    readmeGroup = "Coding agents";
    documentation = {
      name = "GitHub Copilot CLI";
      description = "GitHub Copilot coding agent.";
      url = "https://github.com/github/copilot-cli";
      visibility = "public";
    };
  }
  {
    package = { apm, ... }: apm;
    readmeGroup = "Operating tools";
    documentation = {
      name = "APM";
      description = "Dependency manager for AI agent configuration.";
      url = "https://github.com/microsoft/apm";
      visibility = "public";
    };
  }
  {
    package = { rtk, ... }: rtk;
    readmeGroup = "Operating tools";
    documentation = {
      name = "rtk";
      description = "Command-output optimizer.";
      url = "https://github.com/rtk-ai/rtk";
      visibility = "public";
    };
  }
  {
    package = { livediff, ... }: livediff;
    readmeGroup = "Operating tools";
    documentation = {
      name = "Livediff";
      description = "Watch file diffs live in the terminal.";
      url = "https://github.com/SoCkEt7/Livediff";
      visibility = "public";
    };
  }
  {
    package = { omp, ... }: omp;
    readmeGroup = "Harnesses";
    documentation = {
      name = "OMP";
      description = "Terminal-first AI coding agent.";
      url = "https://github.com/can1357/oh-my-pi";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.tmux;
  }
  {
    package = { agtx, ... }: agtx;
    readmeGroup = "Harnesses";
    documentation = {
      name = "agtx";
      description = "Terminal-native development environment for coding agents.";
      url = "https://github.com/fynnfluegge/agtx";
      visibility = "public";
    };
  }
  {
    package =
      { pkgs, ... }:
      pkgs.vscode-langservers-extracted.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          cp json-language-features/server/dist/node/*.js \
            "$out/lib/extensions/json-language-features/server/dist/node/"
        '';
      });
  }
  {
    package = { pkgs, ... }: pkgs.yaml-language-server;
  }
  {
    package = { pkgs, ... }: pkgs.marksman;
  }
  {
    package = { qmd, ... }: qmd;
    readmeGroup = "Operating tools";
    documentation = {
      name = "QMD";
      description = "On-device search engine for markdown notes, meeting transcripts, and knowledge bases.";
      url = "https://github.com/tobi/qmd";
      visibility = "public";
    };
  }
  {
    package = { agentTop, ... }: agentTop;
    readmeGroup = "Operating tools";
    documentation = {
      name = "agent-top";
      description = "Terminal dashboard for local coding agents.";
      url = "https://agenttop.dev/";
      visibility = "public";
    };
  }
  {
    package = { ollama, ... }: ollama;
    readmeGroup = "Operating tools";
    documentation = {
      name = "Ollama";
      description = "Run local large language models.";
      url = "https://ollama.com/";
      visibility = "public";
    };
  }
  {
    package = { huggingFaceCli, ... }: huggingFaceCli;
    readmeGroup = "Operating tools";
    documentation = {
      name = "Hugging Face CLI";
      description = "Manage Hugging Face Hub models, datasets, Spaces, authentication, and downloads.";
      url = "https://huggingface.co/docs/huggingface_hub/guides/cli";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.herdr-core;
    readmeGroup = "Harnesses";
    documentation = {
      name = "herdr-core";
      description = "Persistent terminal runtime for coding agents.";
      url = "https://github.com/herdrdev/herdr-core";
      visibility = "public";
    };
  }
]
