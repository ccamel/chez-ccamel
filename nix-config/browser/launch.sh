unset ZDOTDIR PI_CONFIG_DIR PI_CODING_AGENT_DIR OMP_PROFILE
export HOME
HOME=$(mktemp -d)
export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
export XDG_RUNTIME_DIR="$HOME/run" GIT_CONFIG_NOSYSTEM=1
agent_dir="$HOME/.omp/agent"

cleanup() {
  rm -rf -- "$HOME"
}
trap cleanup EXIT

mkdir -p "$XDG_CACHE_HOME" "$XDG_RUNTIME_DIR" "$agent_dir" "$HOME/project"
cp "$ATELIER_OMP_CONFIG" "$agent_dir/config.yml"
cp "$ATELIER_ZSHRC" "$HOME/.zshrc"

cd "$HOME/project" || exit
cat >README.md <<'EOF'
# Greeting workshop

Run `./greet "Nix users"` to greet someone. Use `git diff` to review the change
made by OMP. The recorded session opens on startup; no model is called.
EOF
cat >greet <<'EOF'
#!/bin/sh
name=${1:-world}
printf 'Hello, %s!\n' $name
EOF
chmod +x greet

git init -q --initial-branch=main
git add README.md greet
git -c user.name=Workshop -c user.email=workshop@example.invalid commit -qm 'Add greeting script'
cat >greet <<'EOF'
#!/bin/sh
name=${1:-world}
printf 'Hello, %s!\n' "$name"
EOF

session="$agent_dir/workshop.jsonl"
jq -c --arg cwd "$PWD" 'if .type == "session" then .cwd = $cwd else . end' "$ATELIER_SESSION" >"$session"

# Select the recorded model explicitly so OMP does not wait for online discovery.
omp --resume "$session" --model github-copilot/gpt-6.2-sol \
  --offline --no-lsp --no-skills --no-context-files --no-title --motion reduced
