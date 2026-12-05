---
name: dotfiles
description: Continue work on Elias' dotfiles repo (WSL/Ubuntu + macOS dev environment, install.sh, docs). Loads the project context.
disable-model-invocation: true
---

Continue development of the dotfiles repo:

1. Find the repo: `dirname "$(dirname "$(readlink -f ~/.zshrc)")"` (usually `~/code/Elias-Martinelli/dotfiles`).
2. Read `CLAUDE.md` in the repo root completely; it holds structure, conventions, test procedure, pitfalls and open items.
3. Run `git status -sb` and `git log --oneline -8` there and tell me in 3–5 bullets where things stand (uncommitted changes, open items from CLAUDE.md).
4. Then ask what I want to work on. Work from the repo directory.
