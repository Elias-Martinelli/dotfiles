#!/usr/bin/env bash
# Simulated macOS run of install.sh on Linux (no Mac needed): shims for uname, sw_vers, brew and dscl
# make install.sh take its macOS branches in --dry-run. Also checks the bash 3.2 guard via the bash:3.2 image.
# Usage: tests/mac-dryrun.sh   (Docker only needed for the bash 3.2 part)
set -euo pipefail
REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
SIM="$(mktemp -d)"
trap 'rm -rf "$SIM"' EXIT
mkdir -p "$SIM/bin" "$SIM/home"
printf '#!/bin/sh\ncase "$1" in -m) echo arm64;; *) echo Darwin;; esac\n' > "$SIM/bin/uname"
printf '#!/bin/sh\necho 15.1\n' > "$SIM/bin/sw_vers"
printf '#!/bin/sh\ncase "$1" in shellenv) echo "export HOMEBREW_PREFIX=/opt/homebrew";; bundle) exit 1;; esac\n' > "$SIM/bin/brew"
printf '#!/bin/sh\necho "UserShell: /bin/zsh"\n' > "$SIM/bin/dscl"
chmod +x "$SIM/bin/"*

LOG=/tmp/dotfiles-mac-dryrun.log
env -i HOME="$SIM/home" USER=tester PATH="$SIM/bin:/usr/bin:/bin" GIT_NAME="T T" GIT_EMAIL=t@example.com \
  bash "$REPO/install.sh" --dry-run -y > "$LOG" 2>&1
echo "mac dry-run: exit 0, files written to HOME: $(find "$SIM/home" -mindepth 1 | wc -l) (expected 0)"
for pattern in 'macOS 15.1' 'brew bundle install --file=.*Brewfile ' 'Brewfile.apps' 'Library/Application Support/Code/User/settings.json' 'macOS – nicht nötig'; do
  grep -q -- "$pattern" "$LOG" && echo "  ok: $pattern" || { echo "  MISSING: $pattern (see $LOG)"; exit 1; }
done
if grep -q 'apt-get' "$LOG"; then echo "  FAIL: apt-get used on macOS"; exit 1; fi

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  docker run --rm -v "$REPO":/repo:ro bash:3.2 bash -c '
    bash -n /repo/bootstrap.sh && bash /repo/bootstrap.sh --help >/dev/null && echo "bash 3.2: bootstrap.sh ok"
    timeout 10 bash /repo/install.sh --help >/dev/null 2>&1; rc=$?
    [ $rc -eq 1 ] && echo "bash 3.2: install.sh guard ok (exit 1, no loop)" || { echo "bash 3.2: install.sh guard FAILED (exit $rc)"; exit 1; }'
else
  echo "Docker not running: bash 3.2 checks skipped"
fi
