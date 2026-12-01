# chez-ccamel

> 🗄️ My machines. My tools. My environment.

<img src="./banner.webp" alt="banner" width="100%">

[![powered by Nix][powered-by-nix-badge]][powered-by-nix-link]
[![lint-nix-badge][lint-nix-badge]][lint-nix-workflow]
[![build-nix-badge][build-nix-badge]][build-nix-workflow]
[![commits-badge][commits-badge]][commits-page]

[powered-by-nix-badge]: https://img.shields.io/badge/Powered_by-Nix-5277C3.svg?style=for-the-badge&logo=nixos&logoColor=white
[powered-by-nix-link]: https://nixos.org/
[lint-nix-badge]: https://img.shields.io/github/actions/workflow/status/ccamel/chez-ccamel/lint-nix.yml?branch=main&label=Lint%20%2F%20Nix&style=for-the-badge&logo=github
[lint-nix-workflow]: https://github.com/ccamel/chez-ccamel/actions/workflows/lint-nix.yml
[build-nix-badge]: https://img.shields.io/github/actions/workflow/status/ccamel/chez-ccamel/build-nix.yml?branch=main&label=Build%20%2F%20Nix&style=for-the-badge&logo=github
[build-nix-workflow]: https://github.com/ccamel/chez-ccamel/actions/workflows/build-nix.yml
[commits-badge]: https://img.shields.io/github/last-commit/ccamel/chez-ccamel/main?style=for-the-badge&logo=github&color=%237dcfff
[commits-page]: https://github.com/ccamel/chez-ccamel/commits/main

If it's not here, it doesn't exist.

## What's inside

This repository is the environment I use every day. Everything is managed declaratively with [Nix][powered-by-nix-link], versioned, reproducible, and shared across my machines.

It intentionally stays small. Only the tools that shape my workflow belong here.

### Core

The terminal is home. These are the essential tools that define my everyday environment.

<!-- BEGIN_GENERATED_CORE -->
| Tool | Description |
| --- | --- |
| [7-Zip v25.01](https://7-zip.org/) | Command-line utility for creating and extracting archives. |
| [bat v0.26.1](https://github.com/sharkdp/bat) | Cat clone with syntax highlighting. |
| [Btop v1.4.5](https://github.com/aristocratos/btop) | Resource monitor for the terminal. |
| [curl v8.20.0](https://curl.se/) | Command-line HTTP client. |
| [direnv v2.37.1](https://direnv.net/) | Directory-scoped environment variables. |
| [Dust v1.2.4](https://github.com/bootandy/dust) | Intuitive disk usage analyzer. |
| [ExifTool v13.59](https://exiftool.org/) | Command-line toolkit for metadata manipulation. |
| [eza v0.23.4](https://eza.rocks/) | Modern replacement for ls. |
| [fd v10.3.0](https://github.com/sharkdp/fd) | Fast, user-friendly file finder. |
| [fzf v0.67.0](https://github.com/junegunn/fzf) | Fuzzy finder for the command line. |
| [Ghostty v1.3.1](https://ghostty.org/) | Terminal emulator. |
| [Git v2.51.2](https://git-scm.com/) | Distributed version control system. |
| [GitHub CLI v2.93.0](https://cli.github.com/) | GitHub's command-line interface. |
| [Glow v2.1.1](https://github.com/charmbracelet/glow) | Terminal markdown reader. |
| [ImageMagick v7.1.2-23](https://imagemagick.org/) | Command-line toolkit for image manipulation. |
| [jq v1.8.1](https://jqlang.org/) | Command-line JSON processor. |
| [kdbx v0.13.0](https://github.com/daxartio/kdbx) | Terminal password manager for KDBX databases. |
| [lazydocker v0.24.2](https://github.com/jesseduffield/lazydocker) | Terminal UI for Docker. |
| [Lig v1.4.4](https://github.com/KevenGoncalves/lig) | IDE-style autocomplete for the terminal. |
| [Neovim v0.11.7](https://neovim.io/) | Editor built around LazyVim. |
| [poppler-utils v25.10.0](https://poppler.freedesktop.org/) | Command-line utilities for PDF inspection and extraction. |
| [Python v3.13.12](https://www.python.org/) | General-purpose programming language. |
| [qpdf v12.2.0](https://qpdf.sourceforge.io/) | Command-line tools for PDF transformation and inspection. |
| [ripgrep v15.1.0](https://github.com/BurntSushi/ripgrep) | Fast recursive text search. |
| [Starship v1.24.2](https://starship.rs/) | Cross-shell prompt. |
| [Tig v2.6.0](https://jonas.github.io/tig/) | Text-mode interface for Git. |
| [witr v0.3.4](https://github.com/pranshuparmar/witr) | Trace processes and ports back to what started them. |
| [yq v4.50.1](https://github.com/mikefarah/yq) | Portable command-line YAML processor. |
| [zip v3.0](https://infozip.sourceforge.net/) | Command-line utility for creating ZIP archives. |
| [zoxide v0.9.9](https://github.com/ajeetdsouza/zoxide) | Smarter directory navigation. |
| [Zsh v5.9](https://www.zsh.org/) | Interactive shell with vi-mode editing. |
<!-- END_GENERATED_CORE -->

#### Neovim plugins

The curated plugins behind my opinionated [Neovim](https://neovim.io/) setup, built around [LazyVim](https://www.lazyvim.org/).

<!-- BEGIN_GENERATED_NEOVIM_PLUGINS -->
| Plugin | Branch | Commit |
| --- | --- | --- |
| blink-copilot | main | `7ad8209` |
| blink.cmp | main | `78336bc` |
| bufferline.nvim | main | `655133c` |
| catppuccin | main | `edefef7` |
| conform.nvim | master | `016802d` |
| copilot.lua | master | `59403ae` |
| diffview.nvim | main | `4516612` |
| flash.nvim | main | `5f0f270` |
| focal.nvim | main | `25c946b` |
| friendly-snippets | main | `7a1c9f7` |
| git-conflict.nvim | main | `4bbfdd9` |
| gitsigns.nvim | main | `166c031` |
| grug-far.nvim | main | `91b7e58` |
| image.nvim | master | `365e2ac` |
| lazy.nvim | main | `85c7ff3` |
| lazydev.nvim | main | `ff2cbcb` |
| LazyVim | main | `0fa4a84` |
| lualine.nvim | master | `221ce6b` |
| mason-lspconfig.nvim | main | `761d376` |
| mason.nvim | main | `2a6940a` |
| mini.ai | main | `813d10a` |
| mini.icons | main | `5d58117` |
| mini.pairs | main | `e332261` |
| neogit | master | `0468ada` |
| noice.nvim | main | `7bfd942` |
| nui.nvim | main | `10fc361` |
| nvim-lint | master | `6bf29b9` |
| nvim-lspconfig | master | `76f4caf` |
| nvim-treesitter | main | `7caec27` |
| nvim-treesitter-textobjects | main | `5c7b026` |
| nvim-ts-autotag | main | `d7220b5` |
| onedark.nvim | master | `df4792a` |
| persistence.nvim | main | `b20b2a7` |
| plenary.nvim | master | `74b06c6` |
| render-markdown.nvim | main | `a67f826` |
| snacks.nvim | main | `882c996` |
| todo-comments.nvim | main | `31e3c38` |
| tokyonight.nvim | main | `d8e9ca6` |
| trouble.nvim | main | `bd67efe` |
| ts-comments.nvim | main | `a59d609` |
| which-key.nvim | main | `3aab214` |
<!-- END_GENERATED_NEOVIM_PLUGINS -->

### Agentic development

```console
~ > toolbox agentic
~ via ❄️ 🤖
>
```

<!-- BEGIN_GENERATED_AGENTIC -->
My terminal-native playground for building software alongside a small herd of AI agents.

#### Harnesses

The control plane for agent sessions, tool access, configuration, and observable work.

| Component | Role |
| --- | --- |
| [agtx v1.0.6](https://github.com/fynnfluegge/agtx) | Terminal-native development environment for coding agents. |
| [HerdR v0.9.5](https://github.com/ogulcancelik/herdr) | Terminal-native multiplexer for AI coding agents. |
| [OMP v19.4.0](https://github.com/can1357/oh-my-pi) | Terminal-first AI coding agent. |

#### Coding agents

The interchangeable specialist CLIs run within the wider workflow.

| Component | Role |
| --- | --- |
| [Antigravity CLI v1.5.13](https://antigravity.google/product/antigravity-cli) | Google's terminal-native agentic coding CLI. |
| [Claude Code v2.1.140](https://docs.anthropic.com/en/docs/claude-code/overview) | Anthropic's agentic coding CLI. |
| [Codex v0.172.0](https://openai.com/codex/) | OpenAI coding agent. |
| [GitHub Copilot CLI v1.0.114](https://github.com/github/copilot-cli) | GitHub Copilot coding agent. |

#### Extensions and integrations

Harness capabilities installed declaratively with the toolbox.

| Component | Role |
| --- | --- |
| [HerdR Annotate v0.14.0-unstable-2026-11-30](https://github.com/plannotator/herdr-annotate) | Annotate terminal selections and copy them as agent context. |
| [HerdR Bar v0.14.0](https://github.com/jeffarese/herdr-bar) | Cmd+K command bar, agent icons, fuzzy search, and automatic tab titles for HerdR. |
| [HerdR Radar v1.5.2](https://github.com/hhdebb/herdr-radar) | Vendor logos, agent status, and workspace grouping in the HerdR sidebar. |
| [HerdR Remote v0.8.1](https://github.com/dcolinmorgan/herdr-remote) | Monitor and approve HerdR agents from a phone, menu bar, or Telegram. |
| [HerdR Shell Progress v0.5.2](https://github.com/bayoudhi/herdr-shell-progress) | Show live progress for slow shell commands in the HerdR sidebar. |
| [OMP Undo/Redo v1.8.1](https://github.com/Baylar55/omp-undo-redo) | Session-navigation history controls for OMP. |
| [Pi Markdown Export v0.1.1](https://github.com/wassname/pi-md-export) | Export Pi sessions to Markdown files or the system clipboard. |
| [Ponytail v5.3.3](https://github.com/DietrichGebert/ponytail) | Opinionated minimalism modes and skills for OMP. |
| [shepherdr v0.1.0-unstable-2026-07-24](https://github.com/afogel/shepherdr) | Herdr plugin for auditable delegated coding agents. |
| [System Prompt Switch v0.14.3](https://github.com/plantaeart/system-prompt-switch) | Session-scoped system prompt selection for OMP. |

#### Operating tools

Tools for coordination, context, inspection, and efficient terminal output.

| Component | Role |
| --- | --- |
| [APM v0.30.0](https://github.com/microsoft/apm) | Dependency manager for AI agent configuration. |
| [Herd](https://gist.github.com/ccamel/46a021372c326f31fdb3b5a55b238214) | Coordinate multiple AI coding agents. |
| [Hugging Face CLI v2.4.0](https://huggingface.co/docs/huggingface_hub/guides/cli) | Manage Hugging Face Hub models, datasets, Spaces, authentication, and downloads. |
| [Livediff v3.4.0](https://github.com/SoCkEt7/Livediff) | Watch file diffs live in the terminal. |
| [Ollama v0.40.18](https://ollama.com/) | Run local large language models. |
| [QMD v2.9.0](https://github.com/tobi/qmd) | On-device search engine for markdown notes, meeting transcripts, and knowledge bases. |
| [rtk v1.2.1](https://github.com/rtk-ai/rtk) | Command-output optimizer. |
<!-- END_GENERATED_AGENTIC -->

### DevOps

Infrastructure and platform engineering.

```console
~ > toolbox devops
~ via ❄️ 🛠️
>
```

<!-- BEGIN_GENERATED_DEVOPS -->
| Tool | Description |
| --- | --- |
| [dnsutils v9.20.23](https://www.isc.org/bind/) | DNS tools like dig and nslookup. |
| [gcloud v537.0.0](https://cloud.google.com/sdk/gcloud) | Google Cloud command-line interface. |
| [Helm v3.19.1](https://helm.sh/) | Kubernetes package manager. |
| [Helmfile v1.1.9](https://helmfile.readthedocs.io/) | Declarative Helm chart deployment tool. |
| [Hostkeep v0.2.1](https://github.com/volodymyr-malishevskyi/hostkeep) | Terminal UI and command-line editor for hosts files. |
| [k9s v0.50.16](https://k9scli.io/) | Terminal UI for Kubernetes. |
| [kubectl v1.34.3](https://kubernetes.io/docs/reference/kubectl/) | Kubernetes command-line tool. |
| [Kustomize v5.8.0](https://kustomize.io/) | Kubernetes configuration customization tool. |
| [Terraform v1.14.0](https://www.terraform.io/) | Infrastructure as code tool. |
| [Terragrunt v0.93.8](https://terragrunt.gruntwork.io/) | Terraform orchestration and DRY configuration tool. |
| [Trivy v0.66.0](https://trivy.dev/) | Cloud-native vulnerability and misconfiguration scanner. |
| [whois v5.6.5](https://github.com/rfc1036/whois) | Client for the WHOIS directory service. |
<!-- END_GENERATED_DEVOPS -->

## Bootstrap

```sh
mkdir -p ~/src/mine
cd ~/src/mine
git clone https://github.com/ccamel/chez-ccamel.git
cd chez-ccamel
just switch
```
