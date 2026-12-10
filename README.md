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

This is where I build: a terminal, a small herd of agents, and the tools we work with. My environment is declarative, reproducible, and at home on both my machines.

<!-- BEGIN_GENERATED_AGENTIC -->
The pieces that make it mine:

### Harnesses

The control plane for agent sessions, tool access, configuration, and observable work.

| Component | Role |
| --- | --- |
| [agtx v1.0.6](https://github.com/fynnfluegge/agtx) | Terminal-native development environment for coding agents. |
| [HerdR v0.9.5](https://github.com/ogulcancelik/herdr) | Terminal-native multiplexer for AI coding agents. |
| [OMP v19.4.11](https://github.com/can1357/oh-my-pi) | Terminal-first AI coding agent. |

### Coding agents

The interchangeable specialist CLIs run within the wider workflow.

| Component | Role |
| --- | --- |
| [Antigravity CLI v1.5.21](https://antigravity.google/product/antigravity-cli) | Google's terminal-native agentic coding CLI. |
| [Claude Code v2.1.331](https://docs.anthropic.com/en/docs/claude-code/overview) | Anthropic's agentic coding CLI. |
| [Codex v0.174.0](https://openai.com/codex/) | OpenAI coding agent. |
| [GitHub Copilot CLI v1.0.118](https://github.com/github/copilot-cli) | GitHub Copilot coding agent. |

### Extensions and integrations

The integrations that make my harnesses feel at home.

| Component | Role |
| --- | --- |
| [HerdR Annotate v0.21.1-unstable-2026-12-09](https://github.com/plannotator/herdr-annotate) | Annotate terminal selections and copy them as agent context. |
| [HerdR Bar v0.14.0](https://github.com/jeffarese/herdr-bar) | Cmd+K command bar, agent icons, fuzzy search, and automatic tab titles for HerdR. |
| [HerdR Radar v1.5.2](https://github.com/hhdebb/herdr-radar) | Vendor logos, agent status, and workspace grouping in the HerdR sidebar. |
| [HerdR Remote v0.9.0](https://github.com/dcolinmorgan/herdr-remote) | Monitor and approve HerdR agents from a phone, menu bar, or Telegram. |
| [HerdR Shell Progress v0.5.2](https://github.com/bayoudhi/herdr-shell-progress) | Show live progress for slow shell commands in the HerdR sidebar. |
| [OMP Undo/Redo v1.8.1](https://github.com/Baylar55/omp-undo-redo) | Session-navigation history controls for OMP. |
| [Pi Markdown Export v0.1.1](https://github.com/wassname/pi-md-export) | Export Pi sessions to Markdown files or the system clipboard. |
| [Ponytail v5.3.3](https://github.com/DietrichGebert/ponytail) | Opinionated minimalism modes and skills for OMP. |
| [shepherdr v0.1.0-unstable-2026-07-24](https://github.com/afogel/shepherdr) | Herdr plugin for auditable delegated coding agents. |
| [System Prompt Switch v0.14.3](https://github.com/plantaeart/system-prompt-switch) | Session-scoped system prompt selection for OMP. |

### Operating tools

Tools for coordination, context, inspection, and efficient terminal output.

| Component | Role |
| --- | --- |
| [agent-top v0.32.1](https://agenttop.dev/) | Terminal dashboard for local coding agents. |
| [APM v0.40.0](https://github.com/microsoft/apm) | Dependency manager for AI agent configuration. |
| [Herd](https://gist.github.com/ccamel/46a021372c326f31fdb3b5a55b238214) | Coordinate multiple AI coding agents. |
| [Hugging Face CLI v2.4.0](https://huggingface.co/docs/huggingface_hub/guides/cli) | Manage Hugging Face Hub models, datasets, Spaces, authentication, and downloads. |
| [Livediff v3.4.0](https://github.com/SoCkEt7/Livediff) | Watch file diffs live in the terminal. |
| [Ollama v0.40.21](https://ollama.com/) | Run local large language models. |
| [QMD v2.9.0](https://github.com/tobi/qmd) | On-device search engine for markdown notes, meeting transcripts, and knowledge bases. |
| [rtk v1.3.0](https://github.com/rtk-ai/rtk) | Command-output optimizer. |
<!-- END_GENERATED_AGENTIC -->

### Core

The terminal is home. These are the essential tools that define my everyday environment.

<!-- BEGIN_GENERATED_CORE -->
| Tool | Description |
| --- | --- |
| [7-Zip v26.04](https://7-zip.org/) | Command-line utility for creating and extracting archives. |
| [bat v0.26.1](https://github.com/sharkdp/bat) | Cat clone with syntax highlighting. |
| [Btop v1.4.8](https://github.com/aristocratos/btop) | Resource monitor for the terminal. |
| [curl v8.23.0](https://curl.se/) | Command-line HTTP client. |
| [direnv v2.38.2](https://direnv.net/) | Directory-scoped environment variables. |
| [Dust v1.2.7](https://github.com/bootandy/dust) | Intuitive disk usage analyzer. |
| [ExifTool v13.60](https://exiftool.org/) | Command-line toolkit for metadata manipulation. |
| [eza v0.23.5](https://eza.rocks/) | Modern replacement for ls. |
| [fd v10.5.2](https://github.com/sharkdp/fd) | Fast, user-friendly file finder. |
| [fzf v0.75.0](https://github.com/junegunn/fzf) | Fuzzy finder for the command line. |
| [Ghostty v1.4.0](https://ghostty.org/) | Terminal emulator. |
| [Git v2.56.1](https://git-scm.com/) | Distributed version control system. |
| [GitHub CLI v2.106.1](https://cli.github.com/) | GitHub's command-line interface. |
| [Glow v3.0.0](https://github.com/charmbracelet/glow) | Terminal markdown reader. |
| [ImageMagick v7.1.2-36](https://imagemagick.org/) | Command-line toolkit for image manipulation. |
| [jq v1.8.2](https://jqlang.org/) | Command-line JSON processor. |
| [kdbx v0.14.0](https://github.com/daxartio/kdbx) | Terminal password manager for KDBX databases. |
| [lazydocker v0.25.2](https://github.com/jesseduffield/lazydocker) | Terminal UI for Docker. |
| [Lig v1.4.10](https://github.com/KevenGoncalves/lig) | IDE-style autocomplete for the terminal. |
| [Neovim v0.12.7](https://neovim.io/) | Editor built around LazyVim. |
| [poppler-utils v26.11.0](https://poppler.freedesktop.org/) | Command-line utilities for PDF inspection and extraction. |
| [Python v3.14.10](https://www.python.org/) | General-purpose programming language. |
| [qpdf v12.4.2](https://qpdf.sourceforge.io/) | Command-line tools for PDF transformation and inspection. |
| [ripgrep v15.2.0](https://github.com/BurntSushi/ripgrep) | Fast recursive text search. |
| [Starship v1.27.0](https://starship.rs/) | Cross-shell prompt. |
| [Tig v2.6.1](https://jonas.github.io/tig/) | Text-mode interface for Git. |
| [witr v0.4.0](https://github.com/pranshuparmar/witr) | Trace processes and ports back to what started them. |
| [yq v4.54.1](https://github.com/mikefarah/yq) | Portable command-line YAML processor. |
| [zip v3.0](https://infozip.sourceforge.net/) | Command-line utility for creating ZIP archives. |
| [zoxide v0.10.0](https://github.com/ajeetdsouza/zoxide) | Smarter directory navigation. |
| [Zsh v5.9.2](https://www.zsh.org/) | Interactive shell with vi-mode editing. |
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
| conform.nvim | master | `a4938f6` |
| copilot.lua | master | `6b47f91` |
| diffview.nvim | main | `4516612` |
| flash.nvim | main | `5f0f270` |
| focal.nvim | main | `25c946b` |
| friendly-snippets | main | `7a1c9f7` |
| git-conflict.nvim | main | `4bbfdd9` |
| gitsigns.nvim | main | `c932f60` |
| grug-far.nvim | main | `91b7e58` |
| image.nvim | master | `365e2ac` |
| lazy.nvim | main | `85c7ff3` |
| lazydev.nvim | main | `ff2cbcb` |
| LazyVim | main | `855de22` |
| lualine.nvim | master | `221ce6b` |
| mason-lspconfig.nvim | main | `761d376` |
| mason.nvim | main | `2a6940a` |
| mini.ai | main | `813d10a` |
| mini.icons | main | `5d58117` |
| mini.pairs | main | `e332261` |
| neogit | master | `0c367e5` |
| noice.nvim | main | `7bfd942` |
| nui.nvim | main | `10fc361` |
| nvim-lint | master | `6bf29b9` |
| nvim-lspconfig | master | `06aa01d` |
| nvim-treesitter | main | `a7250f6` |
| nvim-treesitter-textobjects | main | `5c7b026` |
| nvim-ts-autotag | main | `d7220b5` |
| onedark.nvim | master | `eefd080` |
| persistence.nvim | main | `b20b2a7` |
| plenary.nvim | master | `74b06c6` |
| render-markdown.nvim | main | `d0eec75` |
| snacks.nvim | main | `e620d01` |
| todo-comments.nvim | main | `31e3c38` |
| tokyonight.nvim | main | `d8e9ca6` |
| trouble.nvim | main | `2013559` |
| ts-comments.nvim | main | `a59d609` |
| which-key.nvim | main | `3aab214` |
<!-- END_GENERATED_NEOVIM_PLUGINS -->

### DevOps

For infrastructure and platform work, I keep a separate DevOps toolbox.

```console
~ > toolbox devops
~ via ❄️ 🛠️
>
```

<!-- BEGIN_GENERATED_DEVOPS -->
| Tool | Description |
| --- | --- |
| [dnsutils v9.20.31](https://www.isc.org/bind/) | DNS tools like dig and nslookup. |
| [gcloud v593.0.0](https://cloud.google.com/sdk/gcloud) | Google Cloud command-line interface. |
| [Helm v4.3.2](https://helm.sh/) | Kubernetes package manager. |
| [Helmfile v1.8.0](https://helmfile.readthedocs.io/) | Declarative Helm chart deployment tool. |
| [Hostkeep v0.2.1](https://github.com/volodymyr-malishevskyi/hostkeep) | Terminal UI and command-line editor for hosts files. |
| [k9s v0.51.0](https://k9scli.io/) | Terminal UI for Kubernetes. |
| [kubectl v1.37.2](https://kubernetes.io/docs/reference/kubectl/) | Kubernetes command-line tool. |
| [Kustomize v5.8.3](https://kustomize.io/) | Kubernetes configuration customization tool. |
| [Terraform v1.17.2](https://www.terraform.io/) | Infrastructure as code tool. |
| [Terragrunt v1.2.1](https://terragrunt.gruntwork.io/) | Terraform orchestration and DRY configuration tool. |
| [Trivy v0.76.2](https://trivy.dev/) | Cloud-native vulnerability and misconfiguration scanner. |
| [whois v5.6.6](https://github.com/rfc1036/whois) | Client for the WHOIS directory service. |
<!-- END_GENERATED_DEVOPS -->

## Bootstrap

```sh
mkdir -p ~/src/mine
cd ~/src/mine
git clone https://github.com/ccamel/chez-ccamel.git
cd chez-ccamel
just switch
```
