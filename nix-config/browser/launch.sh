unset HERDR_SOCKET_PATH HERDR_ENV HERDR_PANE_ID ZDOTDIR PI_CONFIG_DIR PI_CODING_AGENT_DIR OMP_PROFILE
export HOME
HOME=$(mktemp -d)
export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
export XDG_RUNTIME_DIR="$HOME/run" GIT_CONFIG_NOSYSTEM=1
export HERDR_CONFIG_PATH="$XDG_CONFIG_HOME/herdr/config.toml"
agent_dir="$HOME/.omp/agent"

cleanup() {
  if [[ -n ${server_pid:-} ]]; then
    herdr server stop >/dev/null 2>&1 || kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  rm -rf -- "$HOME"
}
trap cleanup EXIT

mkdir -p "$XDG_CONFIG_HOME/herdr" "$XDG_CACHE_HOME" "$XDG_RUNTIME_DIR" "$agent_dir" "$HOME/project"
cp "$ATELIER_HERDR_CONFIG" "$HERDR_CONFIG_PATH"
cp "$ATELIER_OMP_CONFIG" "$agent_dir/config.yml"
cp "$ATELIER_ZSHRC" "$HOME/.zshrc"
herdr integration install omp >/dev/null

cd "$HOME/project" || exit
cat >README.md <<'EOF'
# Greeting workshop

Run `./greet "Nix users"` to greet someone. Use `git diff` to review the change
made by OMP. Its agent tab holds a recorded session; no model is called on startup.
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

herdr server </dev/null >"$HOME/herdr-startup.log" 2>&1 &
server_pid=$!
for ((attempt = 0; attempt < 120; attempt++)); do
  if herdr workspace list >/dev/null 2>&1; then
    break
  fi
  if ! kill -0 "$server_pid" 2>/dev/null; then
    break
  fi
  sleep 0.25
done
# The same tab set as `herd`: a workspace per project, one agentic loop per workspace.
herdr workspace create --cwd "$HOME" --label '🏠' --no-focus >/dev/null
if ! workspace=$(herdr workspace create --cwd "$PWD" --label '🚂 demo' --no-focus); then
  cat "$HOME/herdr-startup.log" >&2
  exit 1
fi
workspace_id=$(jq -er '.result.workspace.workspace_id' <<<"$workspace")
agent_tab=$(jq -er '.result.tab.tab_id' <<<"$workspace")
agent_pane=$(jq -er '.result.root_pane.pane_id' <<<"$workspace")
herdr tab rename "$agent_tab" '🤖 agent' >/dev/null

new_tab() {
  herdr tab create --workspace "$workspace_id" --label "$1" --cwd "$PWD" --no-focus
}
editor_pane=$(new_tab '📝 editor' | jq -er '.result.root_pane.pane_id')
run_pane=$(new_tab '🏃 run' | jq -er '.result.root_pane.pane_id')
new_tab '🖥️ term' >/dev/null
herdr pane split "$run_pane" --direction down --cwd "$PWD" --no-focus >/dev/null

# Select the recorded model explicitly so OMP does not wait for online discovery.
printf -v agent_command '%q ' omp --resume "$session" --model github-copilot/gpt-6.2-sol \
  --offline --no-lsp --no-skills --no-context-files --no-title --motion reduced
herdr pane run "$agent_pane" "printf '%s\n' 'Loading recorded OMP session…'; $agent_command" >/dev/null
herdr pane run "$editor_pane" 'nvim greet' >/dev/null
herdr pane run "$run_pane" './greet "Nix users"' >/dev/null

herdr workspace focus "$workspace_id" >/dev/null
herdr tab focus "$agent_tab" >/dev/null
herdr
