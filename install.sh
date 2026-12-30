#!/usr/bin/env bash
# One-command installer for Antigravity Custom Providers (macOS / Linux)
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/er-sunny-me/antigravity-custom-providers/main/install.sh | bash
#   (Private repo: use `gh repo clone er-sunny-me/antigravity-custom-providers` then `./install.sh`)
# Close Antigravity completely before running. This script never kills or launches Antigravity.

set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/er-sunny-me/antigravity-custom-providers.git}"
INSTALL_DIR="${INSTALL_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/antigravity-custom-providers}"
BRANCH="${BRANCH:-main}"
SKIP_PLUGIN="${SKIP_PLUGIN:-0}"
SKIP_DEPLOY="${SKIP_DEPLOY:-0}"

for tool in git node npm; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Error: $tool is required. Please install Node.js 22.12+ and git first." >&2
    exit 1
  fi
done

node -e '
  const [maj, min] = process.versions.node.split(".").map(Number);
  if (maj < 22 || (maj === 22 && min < 12)) {
    console.error("Node.js 22.12+ is required (found " + process.versions.node + ").");
    process.exit(1);
  }
'

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/scripts/deploy.mjs" ]]; then
  TARGET_DIR="$SCRIPT_DIR"
  echo "Using local repository: $TARGET_DIR"
elif [[ -d "$INSTALL_DIR/.git" ]]; then
  TARGET_DIR="$INSTALL_DIR"
  echo "Updating existing repository: $TARGET_DIR"
  git -C "$TARGET_DIR" fetch origin "$BRANCH"
  git -C "$TARGET_DIR" checkout "$BRANCH"
  git -C "$TARGET_DIR" pull --ff-only origin "$BRANCH"
else
  TARGET_DIR="$INSTALL_DIR"
  echo "Cloning $REPO_URL -> $TARGET_DIR"
  git clone --branch "$BRANCH" --depth 1 "$REPO_URL" "$TARGET_DIR"
fi

cd "$TARGET_DIR"
echo "Installing dependencies..."
npm ci --ignore-scripts

echo "Building addon..."
npm run build

if [[ "$SKIP_PLUGIN" != "1" && -d "$TARGET_DIR/plugin/custom-providers" ]]; then
  PLUGIN_DST="$HOME/.gemini/config/plugins/custom-providers"
  echo "Installing companion plugin -> $PLUGIN_DST"
  mkdir -p "$PLUGIN_DST"
  cp -R "$TARGET_DIR/plugin/custom-providers/." "$PLUGIN_DST/"
fi

if [[ "$SKIP_DEPLOY" != "1" ]]; then
  echo "Close Antigravity before deploying. Installing patch..."
  node "$TARGET_DIR/scripts/deploy.mjs"
fi

echo ""
echo "Done! Reopen Antigravity and check:"
echo "  - Settings -> Models (Provider & Model Manager / Quick Add Provider)"
echo "  - Plugins -> Installed (Custom Providers companion plugin)"
