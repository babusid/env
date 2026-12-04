#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "arm64" ]]; then
  echo "This setup targets Apple Silicon macOS only." >&2
  exit 1
fi

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
username="${USER:?USER is not set}"
home_directory="${HOME:?HOME is not set}"

if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

if ! command -v nix >/dev/null 2>&1; then
  curl -sSf -L https://install.lix.systems/lix | sh -s -- install
fi

if ! command -v nix >/dev/null 2>&1; then
  if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
    # shellcheck disable=SC1091
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  fi
fi

if ! command -v nix >/dev/null 2>&1; then
  echo "Lix installed, but nix is not on PATH yet. Open a new shell and rerun this script." >&2
  exit 1
fi

# Refresh Codex without updating the rest of the environment.
nix flake update codex-cli-nix --flake "path:$repo_dir"

tmp_dir="$(mktemp -d)"
# macOS exposes /var through a symlink; Nix needs the physical /private/var path.
tmp_dir="$(cd -- "$tmp_dir" && pwd -P)"
cleanup() {
  for command_name in codex codex-code-mode-host; do
    link="$home_directory/.local/bin/$command_name"
    if [[ -L "$tmp_dir/$command_name" && ! -e "$link" && ! -L "$link" ]]; then
      mv "$tmp_dir/$command_name" "$link"
    fi
  done
  rm -rf "$tmp_dir"
}
trap cleanup EXIT

cat > "$tmp_dir/flake.nix" <<EOF
{
  inputs.env.url = "path:${repo_dir}";

  outputs = { env, ... }: {
    darwinConfigurations.default = env.lib.mkAppleSiliconMacBook {
      username = "${username}";
      homeDirectory = "${home_directory}";
    };
  };
}
EOF

nix flake lock "$tmp_dir"
darwin_source="$(nix eval --impure --raw --expr "(builtins.getFlake \"$tmp_dir\").inputs.env.inputs.nix-darwin.outPath")"

sudo -v
# Home Manager refuses to replace foreign symlinks. Move aside only the
# standalone installer's links and restore them if activation leaves a gap.
for command_name in codex codex-code-mode-host; do
  link="$home_directory/.local/bin/$command_name"
  if [[ -L "$link" && "$(readlink "$link")" == "$home_directory/.codex/packages/standalone/current/bin/$command_name" ]]; then
    mv "$link" "$tmp_dir/$command_name"
  fi
done

sudo -H env PATH="$PATH" nix run "path:${darwin_source}#darwin-rebuild" -- switch --flake "$tmp_dir#default"

# Remove the old Homebrew CLI after the Nix-managed CLI is active.
/run/current-system/sw/bin/codex --version
if [[ -L /opt/homebrew/bin/codex && -d /opt/homebrew/Caskroom/codex ]]; then
  HOMEBREW_NO_AUTO_UPDATE=1 /opt/homebrew/bin/brew uninstall --cask codex
fi

bash "$repo_dir/setup_rex.sh"
