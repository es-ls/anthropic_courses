#!/usr/bin/env bash
# Idempotent setup for the Anthropic courses (Jupyter notebooks + promptfoo).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# --- System package needed to create Python virtual environments ---
if ! dpkg -s python3.12-venv >/dev/null 2>&1; then
  echo "Installing python3.12-venv..."
  sudo apt-get update -qq
  sudo apt-get install -y python3.12-venv
fi

# --- Python virtual environment + course dependencies ---
if [ ! -x ".venv/bin/python" ]; then
  echo "Creating virtual environment at .venv ..."
  python3 -m venv .venv
fi
./.venv/bin/python -m pip install --upgrade pip
./.venv/bin/pip install -r requirements.txt

# Register the venv as a Jupyter kernel so the notebooks pick it up.
./.venv/bin/python -m ipykernel install --user \
  --name anthropic-courses \
  --display-name "Anthropic Courses (.venv)"

# --- promptfoo (used by the prompt_evaluations lessons) ---
# Use a user-writable npm global prefix so `npm install -g` does not need root.
NPM_PREFIX="$HOME/.npm-global"
mkdir -p "$NPM_PREFIX"
npm config set prefix "$NPM_PREFIX"
export PATH="$NPM_PREFIX/bin:$PATH"
if ! command -v promptfoo >/dev/null 2>&1; then
  echo "Installing promptfoo globally..."
  npm install -g promptfoo
fi

echo "Setup complete."
echo "  - Python venv:      $REPO_ROOT/.venv"
echo "  - Jupyter kernel:   anthropic-courses"
echo "  - promptfoo:        $(command -v promptfoo || echo "$NPM_PREFIX/bin/promptfoo")"
echo
echo "Add your ANTHROPIC_API_KEY (Secrets in the Cloud Agent UI, or a local .env"
echo "file) before running notebook cells that call the Claude API."
