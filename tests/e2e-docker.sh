#!/usr/bin/env bash
# End-to-end test of install.sh in a fresh ubuntu:24.04 container (needs Docker Desktop with WSL integration).
# Runs: full install (-y --grok), second run (idempotency), --links-only, --skip-python --dry-run,
# then checks symlinks, tools in a login zsh, backups, locale and ssh config.
# Usage: tests/e2e-docker.sh [tag]   -> logs in /tmp/dotfiles-e2e/<tag>-*.log
set -uo pipefail
TAG="${1:-e2e}"
REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
OUT=/tmp/dotfiles-e2e
mkdir -p "$OUT"
C="dotfiles-e2e-$TAG"
note() { echo "[$(date +%H:%M:%S)] $*" | tee -a "$OUT/$TAG.status"; }
cleanup() { docker rm -f "$C" >/dev/null 2>&1 || true; }
trap cleanup EXIT
: > "$OUT/$TAG.status"

docker rm -f "$C" >/dev/null 2>&1 || true
note "start container"
docker run -d --name "$C" ubuntu:24.04 sleep infinity >/dev/null || { note "FAIL docker run"; exit 1; }
docker exec "$C" bash -c '
  set -e
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq sudo curl git ca-certificates >/dev/null
  useradd -m -s /bin/bash tester
  echo "tester ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/tester && chmod 440 /etc/sudoers.d/tester
' >"$OUT/$TAG-prep.log" 2>&1 || { note "FAIL prep"; exit 1; }

# Copy the repo and seed "old" dotfiles to exercise backup logic and git identity defaults.
docker cp "$REPO" "$C:/home/tester/dotfiles"
docker exec "$C" bash -c '
  rm -rf /home/tester/dotfiles/.git
  chown -R tester:tester /home/tester/dotfiles
  su - tester -c "printf \"# old zshrc\n\" > ~/.zshrc; printf \"[user]\n\tname = Old Tester\n\temail = old@example.com\n\" > ~/.gitconfig"
'

run_install() { # name args...
  local name="$1"; shift
  local t0=$SECONDS
  docker exec -u tester -w /home/tester/dotfiles "$C" bash -lc "./install.sh $* > /home/tester/$name.log 2>&1; echo EXIT=\$? >> /home/tester/$name.log"
  docker cp "$C:/home/tester/$name.log" "$OUT/$TAG-$name.log"
  note "$name (./install.sh $*): $((SECONDS - t0))s, $(tail -1 "$OUT/$TAG-$name.log")"
}

run_install run1 -y --grok
run_install run2 -y
run_install run3 --links-only -y
run_install run4 --skip-python --dry-run -y

docker exec -u tester "$C" bash -lc '
  for f in ~/.zshrc ~/.zprofile ~/.aliases ~/.gitconfig ~/.ssh/config ~/.claude/settings.json ~/.claude/CLAUDE.md ~/.claude/rules ~/.claude/skills/dotfiles ~/.vscode-server/data/Machine/settings.json ~/.codex/config.toml; do
    if [ -L "$f" ]; then echo "LINK $f -> $(readlink "$f")"; elif [ -e "$f" ]; then echo "FILE $f"; else echo "MISSING $f"; fi
  done
  git config --file ~/.gitconfig.local --get-regexp "^user\."
  find ~/.dotfiles-backup -type f 2>/dev/null
  zsh -lic "pyenv version; uv --version; ruff --version; node --version; claude --version; codex --version; grok --version; gh --version | head -1; command -v bwrap; type update-all | head -1; dotfiles && pwd; echo LANG=\$LANG" 2>&1
  ssh -G github.com | grep -E "^(user|identitiesonly) "
' >"$OUT/$TAG-state.log" 2>&1
note "state: $OUT/$TAG-state.log"
grep -q 'EXIT=0' "$OUT/$TAG-run1.log" && grep -q 'EXIT=0' "$OUT/$TAG-run2.log" \
  && grep -q 'nichts – alles war bereits vorhanden' "$OUT/$TAG-run2.log" && note "RESULT: OK" || note "RESULT: CHECK LOGS"
