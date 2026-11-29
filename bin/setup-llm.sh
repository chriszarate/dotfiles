#!/usr/bin/env bash

# Start the local llama.cpp server. This script downloads no models:
# llama-server fetches each `hf-repo` model in agents/models.conf into the
# Hugging Face cache (~/.cache/huggingface/hub) the first time it loads it.

set -euo pipefail

# Relative to home directory.
DOTFILES="$HOME/.dotfiles"
MODELS_DIR="${LLM_MODELS_DIR:-$HOME/Code/models}"

die() {
	printf '❌ %s\n' "$*" >&2
	exit 1
}

# llama-server runs the models. fish/functions/llm_cmd.fish needs jq and curl.
for tool in llama-server jq curl; do
	command -v "$tool" >/dev/null 2>&1 ||
		die "$tool not found. Run bin/setup-homebrew.sh first."
done

# launchd/org.zzz.llama-server.plist changes to this directory before it
# starts the server, and exits if the directory is missing. A `model =` line
# in models.conf is a path relative to it.
mkdir -p "$MODELS_DIR"

if [ "$(uname)" != "Darwin" ]; then
	echo "⚠️  The server runs as a launchd agent, which needs macOS; not started."
	exit 0
fi

# Installs the agent and starts it now and at each login. If the agent is
# already loaded, this restarts it.
"$DOTFILES/bin/launchd-create.sh" org.zzz.llama-server

echo "🎉 Local LLM server started on port 4040. The first load of a model"
echo "   downloads it; follow progress in ~/Library/Logs/llama-server.log."
echo "   Press ctrl-e in fish to turn a prompt into a command."
