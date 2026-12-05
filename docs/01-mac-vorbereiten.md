# Mac vorbereiten: Terminal, Homebrew und die Installation

Diese Anleitung ist das Gegenstück zu [01-windows-vorbereiten.md](01-windows-vorbereiten.md) für einen Mac. Auf dem Mac braucht es kein WSL: macOS ist selbst ein Unix-System, alle Werkzeuge laufen direkt. Darum ist der Weg kürzer. Ein einziger Befehl im Terminal richtet alles ein, auch Homebrew (den Paketmanager für den Mac) und auf Wunsch die Apps. Rechne mit 20 bis 40 Minuten, je nach Internet.

Am Ende hast du dieselbe Umgebung wie unter Windows: zsh mit oh-my-zsh, Python (pyenv, uv, ruff), Git und GitHub CLI, VS Code, Claude Code, optional Codex und Grok, Docker Desktop.

> 💡 **Für Einsteiger:** Ein **Terminal** ist ein Fenster, in das du Befehle als Text eintippst und mit der Eingabetaste (Enter, ↩) abschickst. Der Mac antwortet ebenfalls als Text. In dieser Anleitung stehen alle Befehle in grauen Kästen. Kopiere sie genau so (Cmd + C, im Terminal Cmd + V), drück Enter und lies, was zurückkommt.

## Voraussetzungen

| Voraussetzung | So prüfst du es |
|---|---|
| macOS 15 (Sequoia) oder neuer, Apple-Chip (M1, M2, …) oder Intel | Apfel-Menü oben links → „Über diesen Mac". Dort stehen macOS-Version und Chip. Homebrew unterstützt offiziell nur macOS 15 und neuer; auf älteren Versionen warnt es, die Installation kann klappen, ist aber nicht garantiert. |
| Ein Benutzerkonto mit Administratorrechten | Systemeinstellungen → „Benutzer:innen & Gruppen": Unter deinem Namen steht „Admin". Homebrew braucht das einmal für die Installation. |
| Internet und rund 15 GB freier Speicher | Apfel-Menü → „Über diesen Mac" → „Weitere Infos" → „Speicher". Docker Desktop und Xcode-Werkzeuge brauchen einige Gigabyte. |
| Ein GitHub-Konto (gratis) | Auf <https://github.com> registrieren. |
| Ein Claude-Konto mit Pro- oder Max-Abo | Claude Code läuft nicht mit dem Gratis-Plan. Konto auf <https://claude.ai> anlegen. |
| Optional: ein bezahltes ChatGPT-Konto | Nur nötig für die Codex CLI aus [05-chatgpt-codex.md](05-chatgpt-codex.md). |

## 1. Terminal öffnen

1. Cmd + Leertaste drücken (öffnet die Spotlight-Suche).
2. `Terminal` tippen und Enter drücken.

Es öffnet sich ein Fenster mit einer Zeile wie `deinname@MacBook ~ %`. Das `%` am Ende heisst: Das Terminal wartet auf einen Befehl.

> 💡 **Für Einsteiger:** Leg das Terminal ins Dock, du brauchst es oft: Rechtsklick (oder Ctrl + Klick) auf das Terminal-Symbol im Dock → „Optionen" → „Im Dock behalten".

## 2. Installation starten

Kopiere diesen Befehl komplett ins Terminal und drück Enter:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Elias-Martinelli/dotfiles/main/bootstrap.sh)
```

Was jetzt der Reihe nach passiert:

1. **Homebrew wird installiert** (nur beim ersten Mal). Das Skript erklärt, was es tun wird, und fragt:
   - `Press RETURN/ENTER to continue` → Enter drücken.
   - `Password:` → dein **Mac-Passwort** eingeben (das, mit dem du dich am Mac anmeldest) und Enter.

   > 💡 **Für Einsteiger:** Beim Eintippen des Passworts erscheinen **keine Zeichen**, nicht einmal Sternchen. Das ist normal und eine Sicherheitsfunktion. Einfach blind tippen und Enter drücken.

   Homebrew installiert dabei die „Xcode Command Line Tools" von Apple (bringen unter anderem `git` mit). Das dauert 5 bis 15 Minuten. Erscheint ein Fenster „Möchtest du die Befehlszeilen-Entwicklerwerkzeuge jetzt installieren?", klick auf „Installieren" und warte, bis es fertig ist.
2. **Eine aktuelle bash wird installiert.** macOS bringt nur eine sehr alte Version mit, unser Installer braucht eine neuere. Das geht schnell und ohne Rückfrage.
3. **Das Repo wird nach `~/code/dotfiles` geladen** und der Installer `install.sh` startet.
4. **Der Installer stellt seine Fragen** (Details in [02-installation.md](02-installation.md#die-fragen-des-installers)):
   - Name und E-Mail für Git
   - Codex CLI installieren? (Vorgabe: Ja)
   - Grok CLI installieren? (Vorgabe: Nein)
   - **Mac-Apps installieren?** (Vorgabe: Ja): VS Code, Claude-Desktop-App, ChatGPT-App und Docker Desktop. Brauchst du einzelne Apps nicht, sag hier Nein und installiere sie später von Hand, oder entferne vorher die Zeile in `packages/Brewfile.apps`.
5. **Danach läuft alles von allein** (10 bis 20 Minuten, am längsten dauert das Kompilieren von Python). Bei den Apps kann Homebrew noch einmal nach deinem Mac-Passwort fragen.

Am Ende steht `✅ Fertig.` und eine Liste mit den nächsten Schritten.

> ⚠️ Bricht etwas ab (zum Beispiel weil das WLAN weg war), starte denselben Befehl einfach noch einmal. Alles, was schon erledigt ist, wird übersprungen.

## 3. Nach der Installation

1. **Terminal schliessen und neu öffnen** (Cmd + Q, dann wieder über Spotlight). Erst dann sind alle Einstellungen aktiv.
2. **Anmelden**, wie in [02-installation.md, Abschnitt Logins](02-installation.md#3-logins) beschrieben: `gh auth login`, dann `claude`, optional `codex` und `grok login`.
3. **Apps beim ersten Start bestätigen.** macOS fragt bei jeder neu installierten App einmal „… ist ein aus dem Internet geladenes Programm. Möchtest du es wirklich öffnen?". Mit „Öffnen" bestätigen.
4. **Docker Desktop** (falls installiert) einmal aus dem Programme-Ordner starten und die Bedingungen akzeptieren. `docker` im Terminal funktioniert nur, solange Docker Desktop läuft.
5. **VS Code** aus dem Terminal öffnen:

   ```bash
   mkdir -p ~/code && cd ~/code && code .
   ```

   Meldet das Terminal `code: command not found`, öffne VS Code einmal über das Launchpad, drück Cmd + Shift + P, tippe `Shell Command: Install 'code' command in PATH` und bestätige. Dann ein neues Terminal öffnen.

## Was auf dem Mac anders ist als unter Windows

| Thema | Windows (WSL) | Mac |
|---|---|---|
| Linux-Umgebung | WSL 2 mit Ubuntu, Einrichtung über `windows/setup.ps1` | nicht nötig, macOS läuft direkt |
| Programme installieren | `apt` mit `packages/apt.txt` | Homebrew mit `packages/Brewfile` und `packages/Brewfile.apps` |
| Apps (VS Code, Claude, ChatGPT, Docker) | `windows/setup.ps1` per winget | Frage „Mac-Apps installieren?" im Installer |
| VS-Code-Einstellungen aus dem Repo | `~/.vscode-server/data/Machine/settings.json` | `~/Library/Application Support/Code/User/settings.json` |
| SSH-Passphrase merken | ssh-agent pro Sitzung | macOS-Schlüsselbund (`UseKeychain yes` in `ssh/config`) |
| Alles aktualisieren | `update-all` (apt + Werkzeuge) | `update-all` (Homebrew + Werkzeuge) |
| Dateien im Finder öffnen | `explorer.exe .` (Alias `open`) | `open .` (eingebaut) |
| In die Zwischenablage kopieren | `clip.exe` (Alias `pbcopy`) | `pbcopy` (eingebaut) |
| GPU für Machine Learning | NVIDIA mit CUDA | Apple-Chip mit „MPS" in PyTorch (`torch.backends.mps.is_available()`), kein CUDA |

Alles andere (zsh, Aliasse, Python, Git, Claude Code, Codex, Grok) funktioniert genau gleich und ist in den übrigen Anleitungen beschrieben.

## Häufige Stolpersteine

| Problem | Lösung |
|---|---|
| `brew: command not found` direkt nach der Homebrew-Installation | Terminal schliessen und neu öffnen. Hilft das nicht, den Installer erneut starten: Er trägt Homebrew über `zsh/zprofile` in den Suchpfad ein. |
| `install.sh braucht bash 4 oder neuer` | Du hast `install.sh` direkt gestartet, bevor Homebrew da war. Den Befehl aus Schritt 2 (bootstrap) verwenden, oder `brew install bash` und dann `./install.sh` erneut. |
| Fenster „Befehlszeilen-Entwicklerwerkzeuge installieren" erscheint und nichts geht weiter | Im Fenster auf „Installieren" klicken, warten, bis es fertig ist, dann den Befehl aus Schritt 2 erneut starten. |
| `xcrun: error: invalid active developer path` (oft nach einem macOS-Update) | Die Xcode-Werkzeuge neu installieren: `xcode-select --install` |
| Python-Kompilieren bricht ab (`BUILD FAILED`) | Die Build-Pakete nachinstallieren: `brew bundle install --file=packages/Brewfile` im Repo-Ordner, dann den Installer erneut starten. |
| Passwort wird bei `sudo` oder Homebrew nicht akzeptiert | Es ist das Passwort deines Mac-Benutzerkontos. Dein Konto muss Administratorrechte haben (siehe Voraussetzungen). |

Weitere Fälle stehen in [99-troubleshooting.md](99-troubleshooting.md).

## Weiter geht es

Lies in [02-installation.md](02-installation.md) ab „Nach der Installation" weiter. Dort sind Prüfbefehle und Logins erklärt; die WSL-spezifischen Abschnitte (wsl.conf) kannst du auf dem Mac überspringen.
