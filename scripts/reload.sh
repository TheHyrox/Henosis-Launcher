#!/usr/bin/env bash
set -e

# Resolve repository root directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$REPO_DIR"

OS="$(uname -s)"

echo "=========================================="
echo " [Henosis] Building and Reloading Launcher"
echo "=========================================="

if [ "$OS" = "Darwin" ]; then
  echo "==> 1. Compiling macOS app bundle (Tauri + Vite)..."
  npx tauri build --bundles app

  echo "==> 2. Stopping running Henosis instance..."
  pkill -x "Henosis Launcher" 2>/dev/null || pkill -x "henosis-launcher" 2>/dev/null || true
  sleep 0.5

  echo "==> 3. Launching Henosis Launcher.app..."
  open "src-tauri/target/release/bundle/macos/Henosis Launcher.app"
else
  echo "==> 1. Compiling production bundle (Tauri + Vite)..."
  npx tauri build --no-bundle

  echo "==> 2. Reloading systemd user daemon..."
  systemctl --user daemon-reload

  echo "==> 3. Restarting henosis.service..."
  systemctl --user restart henosis.service
fi

echo "=========================================="
echo " [Henosis] Successfully built and reloaded! "
echo "=========================================="
