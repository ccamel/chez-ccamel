set shell := ["bash", "-euo", "pipefail", "-c"]

skills_ref := "69ef37e9424c0a7ea9dd2293b559e43ec8176379"
skill_check := "1.2.0"

# Show available recipes without changing the system.
default:
    @just --list

# Switch the selected host configuration (--pull, --gc, forge, tinymac).
switch *args:
    #!/usr/bin/env bash
    set -euo pipefail
    host="$(hostname -s)"
    do_pull=false
    do_gc=false
    for arg in {{ args }}; do
        case "$arg" in
            --pull) do_pull=true ;;
            --gc) do_gc=true ;;
            forge|tinymac) host="$arg" ;;
            *) echo "invalid switch argument '$arg'; expected --pull, --gc, forge, or tinymac" >&2; exit 1 ;;
        esac
    done
    if [ "$do_pull" = true ]; then
        test "$(git branch --show-current)" = "main" || { echo "switch --pull only allowed on main branch" >&2; exit 1; }
        git diff --quiet && git diff --cached --quiet || { echo "refusing to pull with tracked local changes" >&2; exit 1; }
    fi
    if [ "$do_gc" = true ]; then
        nix store gc
    fi
    if [ "$do_pull" = true ]; then
        git pull --ff-only origin main
    fi
    case "$host" in
        forge) sudo nixos-rebuild switch --flake ./nix-config#forge ;;
        tinymac) sudo darwin-rebuild switch --flake ./nix-config#tinymac ;;
        *) echo "invalid host '$host'; expected forge or tinymac" >&2; exit 1 ;;
    esac

# Build the workshop Pages artifact; emulates aarch64 temporarily (sudo) where needed.
workshop-build $site_url="":
    bash scripts/with-aarch64-emulation.sh bash scripts/build-workshop-pages.sh "$site_url"

# Build and serve the workshop with the TryNix frontend on loopback.
workshop-serve $port="4179": workshop-build
    #!/usr/bin/env bash
    set -euo pipefail
    # Use the published static site; no local build of TryNix's emulator toolchain.
    frontend=$(nix build --accept-flake-config --max-jobs 0 --no-link --print-out-paths 'github:fzakaria/trynix/4891a14f1ee9bb5e438be13158e9a75f5c223a5e#packages.x86_64-linux.site')
    exec python3 scripts/serve-workshop-pages.py "$port" "$frontend"

# Check formatting of tracked Nix files.
check-fmt:
    git ls-files -z -- '*.nix' | while IFS= read -r -d '' file; do if test -f "$file"; then printf '%s\0' "$file"; fi; done | xargs -0 nix run --inputs-from ./nix-config nixpkgs#nixfmt-rfc-style -- --check

# Check formatting and linting of tracked Lua files.
check-lua:
    git ls-files -z -- '*.lua' | xargs -0 nix run --inputs-from ./nix-config nixpkgs#stylua -- --check
    git ls-files -z -- '*.lua' | xargs -0 nix run --inputs-from ./nix-config nixpkgs#lua51Packages.luacheck --

# Lint Python scripts.
check-python:
    nix run --inputs-from ./nix-config nixpkgs#ruff -- check scripts

# Lint tracked shell scripts.
check-shell:
    git ls-files -z -- '*.sh' | xargs -0 nix run --inputs-from ./nix-config nixpkgs#shellcheck -- --shell=bash

# Run Python unit tests.
test-python:
    python3 -m unittest discover -s scripts/tests -v

# Validate agent skills with the same tools as CI.
check-skills:
    nix shell --inputs-from ./nix-config nixpkgs#uv nixpkgs#nodejs_24 nixpkgs#python3 nixpkgs#git --command bash -euo pipefail -c 'for dir in .agents/skills/*/; do uvx --from "git+https://github.com/agentskills/agentskills.git@{{ skills_ref }}#subdirectory=skills-ref" skills-ref validate "$dir"; done; npx --yes skill-check@{{ skill_check }} check --no-security-scan .agents/skills'

# Generate README tool tables from curated Nix metadata.
generate-readme:
    python3 scripts/generate-readme.py

# Verify generated README tool tables are current.
check-readme:
    python3 scripts/generate-readme.py --check

# Verify both tracked secrets decrypt successfully.
check-secrets:
    cd nix-config && sops --decrypt secrets/git-mine.yaml > /dev/null
    cd nix-config && sops --decrypt secrets/git-corp.yaml > /dev/null

# Run repository checks; secret validation is explicit via check-secrets.
check: check-fmt check-lua check-python check-shell test-python check-readme check-skills
    cd nix-config && nix flake check --all-systems . && nix run --inputs-from . nixpkgs#statix -- check .

# Format tracked Nix files.
fmt:
    git ls-files -z -- '*.nix' | while IFS= read -r -d '' file; do if test -f "$file"; then printf '%s\0' "$file"; fi; done | xargs -0 nix run --inputs-from ./nix-config nixpkgs#nixfmt-rfc-style --
    git ls-files -z -- '*.lua' | xargs -0 nix run --inputs-from ./nix-config nixpkgs#stylua --

# Update all flake inputs, managed resources, and Neovim's resolver lock.
update:
    just update-input
    just update-resource
    just update-neovim
    just generate-readme

# Update all flake inputs, or one when specified.
update-input input='':
    if test -n "{{ input }}"; then nix flake update --flake ./nix-config "{{ input }}"; else nix flake update --flake ./nix-config; fi

# Update every managed resource, or selected resources.
update-resource *resources:
    python3 scripts/update-resource.py {{ resources }}
    just generate-readme

# Refresh Lazy-managed Neovim plugins without touching user state.
update-neovim:
    tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT; mkdir -p "$tmp/config" "$tmp/data"; cp -R nix-config/home/modules/neovim/config "$tmp/config/nvim"; XDG_CONFIG_HOME="$tmp/config" XDG_DATA_HOME="$tmp/data" nix run --inputs-from ./nix-config nixpkgs#neovim -- --headless "+Lazy! sync" +qa; cp "$tmp/config/nvim/lazy-lock.json" nix-config/home/modules/neovim/config/lazy-lock.json

# Show resolved flake metadata.
metadata:
    nix flake metadata ./nix-config

# Edit one supported secret.
edit-secret secret:
    case "{{ secret }}" in git-mine.yaml) cd nix-config && sops secrets/git-mine.yaml ;; git-corp.yaml) cd nix-config && sops secrets/git-corp.yaml ;; *) echo "invalid secret '{{ secret }}'; expected git-mine.yaml or git-corp.yaml" >&2; exit 1 ;; esac

# Remove ignored build artifacts.
clean:
    git clean -fdX -- ':(glob)**/result' ':(glob)**/result-*' ':(glob)**/target' ':(glob)**/.direnv' ':(glob)**/.DS_Store'

# Collect currently unused Nix store paths.
gc:
    nix-collect-garbage

# Delete all old Nix generations.
gc-old:
    sudo nix-collect-garbage -d
