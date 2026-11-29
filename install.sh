#!/usr/bin/env bash
set -euo pipefail

repo=https://github.com/d1ll3x/dotfiles.git
dir=${DOTFILES_DIR:-$HOME/projects/github.com/d1ll3x/dotfiles}

if ! command -v git >/dev/null || ! command -v curl >/dev/null; then
  if command -v pacman >/dev/null; then
    sudo pacman -Syu --needed --noconfirm git curl
  elif command -v apt-get >/dev/null; then
    sudo apt-get update && sudo apt-get install -y git curl
  elif command -v dnf >/dev/null; then
    sudo dnf install -y git curl
  else
    echo "No pacman, apt-get or dnf found: install git and curl yourself" >&2
    exit 1
  fi
fi

# Bare layout: git data in $dir/.bare, trunk checked out at $dir/main (agents/scripts/git-bare).
if [[ ! -d $dir/.bare ]]; then
  if [[ -e $dir ]]; then
    echo "$dir exists without .bare/: move it away and re-run" >&2
    exit 1
  fi
  git clone "$repo" "$dir"
  bash "$dir/agents/scripts/git-bare" convert "$dir"
fi

export PATH="$HOME/.local/bin:$PATH"
command -v mise >/dev/null || curl -fsSL https://mise.run | sh

profile=${1:-}
if [[ $profile != personal && $profile != work ]]; then
  PS3="Profile for this machine: "
  select profile in personal work; do
    [[ -n $profile ]] && break
  done
fi

# Global mise config is the repo's mise/ folder, linked from the main/ worktree.
config=${XDG_CONFIG_HOME:-$HOME/.config}/mise
if [[ ! -L $config ]]; then
  if [[ -e $config ]]; then
    echo "$config exists: move it away and re-run" >&2
    exit 1
  fi
  mkdir -p "$(dirname "$config")"
  ln -s "$dir/main/mise" "$config"
fi

mise -E "$profile" bootstrap --save-env
