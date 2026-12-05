# dotfiles – Projektkontext für Claude Code

Persönliches, **öffentliches** Repo (github.com/Elias-Martinelli/dotfiles), mit dem Elias und Einsteiger (sein Vater) eine komplette Entwicklungsumgebung aufbauen: Windows 11 + WSL 2 + Ubuntu 24.04 **oder** macOS (Homebrew). Python (pyenv, uv, ruff), zsh/oh-my-zsh, Git/gh, VS Code, Docker Desktop, Claude Code (primär), Codex und Grok (optional).

Nicht verwechseln: `claude/CLAUDE.md` sind Elias' persönliche Anweisungen für alle Projekte (verlinkt nach `~/.claude/CLAUDE.md`). **Diese** Datei hier gilt nur für die Arbeit am Repo.

## Aufbau

| Pfad | Zweck |
|---|---|
| `install.sh` | Haupt-Installer, 12 Schritte, idempotent, `--dry-run`, `--links-only`, `--skip-*`, `--no-codex`, `--grok`/`--no-grok`, `--no-apps` (Mac). Läuft unter Ubuntu und macOS; startet sich auf dem Mac unter Homebrew-bash ≥ 4 neu. |
| `bootstrap.sh` | Einzeiler-Einstieg (`bash <(curl …)`), muss **bash-3.2-tauglich** bleiben. Mac: installiert Homebrew + bash. |
| `windows/setup.ps1` | Windows-Seite per winget (WSL, Terminal, VS Code, Docker, Claude, ChatGPT). Reines ASCII, ohne BOM (PowerShell 5.1). |
| `packages/` | `apt.txt`, `Brewfile`, `Brewfile.apps`, `uv-tools.txt`, `vscode-extensions.txt` |
| `zsh/`, `git/`, `ssh/`, `vscode/` | Konfiguration, per Symlink nach `~` |
| `claude/` | `settings.json`, `CLAUDE.md`, `rules/`, `skills/` → Symlinks nach `~/.claude/` |
| `codex/config.toml` | Vorlage, wird nach `~/.codex/` **kopiert** (kein Symlink, Codex schreibt Rechnerdaten hinein) |
| `docs/` | Anleitungen auf Deutsch (01 Windows, 01 Mac, 02 Installation, 03 Python, 04 Claude, 05 ChatGPT/Codex/Grok, 06 Git, 07 Alltag, 99 Troubleshooting) |
| `tests/` | `e2e-docker.sh` (frisches Ubuntu im Container, 4 Läufe), `mac-dryrun.sh` (simulierter Mac + bash 3.2) |

## Konventionen

- Doku, Kommentare in Doku-Dateien und Skript-Ausgaben: **Deutsch, Schweizer Rechtschreibung (nie ß)**, du-Form. Commit-Messages und Code-Kommentare in neuen Skripten: Englisch.
- Keine Claude-Attribution in Commits/PRs. Kleine thematische Commits, nur auf ausdrückliche Anweisung committen/pushen.
- Keine erfundenen Befehle, Flags, Paket- oder Extension-IDs: gegen offizielle Quellen prüfen. Claude-Code-Doku als Roh-Markdown: `curl -sL https://code.claude.com/docs/en/<seite>.md`. Homebrew-Namen: `https://formulae.brew.sh/api/{formula,cask}/<name>.json`. winget: `powershell.exe -NoProfile -Command "winget search --id <ID> -e"`.
- Alles Schreibende in `install.sh` läuft über `run`/`run_sh` (respektieren `--dry-run`). Jeder Schritt braucht eine „bereits vorhanden"-Prüfung.
- Ändert sich ein Flag, Schritt oder Alias: README, `docs/02-installation.md` und ggf. `docs/07-alltag.md` mitziehen. `docs/04` spiegelt `claude/settings.json` 1:1 als JSON-Block.

## Testen (vor jedem Commit)

```bash
export PATH="$HOME/.local/bin:$PATH"
bash -n install.sh bootstrap.sh && uvx --from shellcheck-py shellcheck -S warning install.sh bootstrap.sh tests/*.sh
zsh -n zsh/zshrc zsh/zprofile zsh/aliases zsh/zshrc.local.example
T=$(mktemp -d); HOME=$T bash install.sh --dry-run -y >/dev/null; find "$T" -mindepth 1 | wc -l   # muss 0 sein
tests/mac-dryrun.sh            # Mac-Pfad + bash-3.2-Guard
tests/e2e-docker.sh            # ~8 Min., braucht laufendes Docker Desktop mit WSL-Integration
```

Secret-Scan vor jedem Push (nicht nur bekannte Präfixe!):

```bash
git log -p origin/main..HEAD | grep -E '^\+' | grep -iE 'export [A-Z_]*(TOKEN|KEY|SECRET|PASSWORD)[A-Z_]*="[^"<$]{8,}|apify_api_|sk-|gh[pousr]_|github_pat_|PRIVATE KEY'
```

## Stolperfallen (alle schon einmal passiert)

- **Symlinks schreiben ins öffentliche Repo:** Alles, was jemand in `~/.zshrc`, `~/.gitconfig`, `~/.claude/settings.json` einträgt, landet im Repo. Ein `export APIFY_TOKEN=…` in `~/.zshrc` wurde nur dank GitHub Push Protection gestoppt. Geheimnisse gehören nach `~/.zshrc.local` / `~/.gitconfig.local`.
- **Claude Code schreibt selbst** in `claude/settings.json` (`/config`, `/model`, Auto-Modus-Frage, `modelSettings`). Vor Commits `git diff claude/settings.json` ansehen. `permissions.defaultMode` muss `"default"` (Manual) bleiben; Elias nutzt Auto nur lokal über die `claude()`-Funktion in `~/.zshrc.local`.
- **Fremd-Installer hängen Zeilen an die zshrc:** uv (`UV_NO_MODIFY_PATH=1`), nvm (`PROFILE=/dev/null`), Grok (`SHELL=/bin/sh`), Codex (`CODEX_NON_INTERACTIVE=1`, sonst blockiert „Start Codex now?"). PATH-Einträge setzt `zsh/zshrc` selbst.
- **bash 3.2 auf macOS:** `bootstrap.sh` und der Kopf von `install.sh` (bis zum Re-exec) dürfen nur bash-3.2-Syntax nutzen. Re-exec nur in eine bash ≥ 4 und nur einmal (`DOTFILES_REEXEC`), sonst Endlosschleife.
- **`set -euo pipefail`:** `run_sh` nutzt `bash -o pipefail`, sonst meldet ein gescheitertes `curl | sh` Erfolg. `$USER` kann fehlen (`: "${USER:=$(id -un)}"`).
- **WSL-Erkennung** über `WSL_DISTRO_NAME`/WSLInterop, nicht über `/proc/version` (Docker-Container auf dem WSL-Kernel).
- **Docker Desktop** schaltet nach Updates manchmal die WSL-Integration aus (Settings → Resources → WSL integration → Ubuntu).
- **Homebrew** unterstützt offiziell erst macOS 15. Formel heisst `sqlite` (nicht `sqlite3`); `tcl-tk@8` ist veraltet und bewusst weggelassen.

## Offene Punkte

- macOS-Pfad ist **nie auf einem echten Mac** gelaufen (nur Simulation + bash:3.2-Image). Erster echter Lauf: Ausgabe prüfen und Befunde einarbeiten.
- Codex-Extension `openai.chatgpt` auf der Windows-Seite von VS Code liess sich per CLI nicht installieren (hängt) – von Hand über die Extensions-Ansicht.
- Die ersten beiden Commits (`6ddacc7`, `658b231`) enthalten noch `Co-Authored-By: Claude`; Entfernen bräuchte einen Force-Push auf `main` (bewusst nicht gemacht).
