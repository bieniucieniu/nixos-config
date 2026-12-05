#!/usr/bin/env bash
# Generate fish completions for CLIs that are installed; remove stale ones for
# CLIs that are not. Usage: gen-fish-completions.sh <completions-dir>
set -u

out="${1:?usage: $0 <completions-dir>}"

# Activation scripts run with a minimal PATH, so add the usual install places.
PATH="$PATH:$HOME/.nix-profile/bin:/etc/profiles/per-user/$USER/bin:/run/current-system/sw/bin"
PATH="$PATH:$HOME/.bun/bin:/usr/local/bin:/opt/homebrew/bin:/opt/local/bin"
export PATH

mkdir -p "$out"

# name -> command printing fish completions to stdout
gen() {
  local name="$1"
  shift
  local file="$out/$name.fish"
  if command -v "$name" >/dev/null 2>&1; then
    local tmp
    tmp="$(mktemp)"
    if "$@" >"$tmp" 2>/dev/null && [ -s "$tmp" ]; then
      mv "$tmp" "$file"
      echo "fish completions: $name"
    else
      rm -f "$tmp"
      echo "fish completions: $name failed, skipped" >&2
    fi
  else
    rm -f "$file"
  fi
}

gen docker docker completion fish
gen bun env SHELL=fish bun completions
gen amper amper generate-completion fish

exit 0
