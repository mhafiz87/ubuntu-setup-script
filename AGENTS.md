# AGENTS.md

## Git workflow

- **Branch naming:** `<type>/<kebab-case-summary>` — types: `feat`, `fix`, `refactor`,
  `chore`, `docs`. Examples: `feat/setup-script`, `fix/ufw-prompt`, `feat/anydesk-install`.
- **Commit messages:** Conventional Commits (`feat:`/`fix:`/`refactor:`/`chore:`/`docs:`),
  subject ≤ 72 chars, body lines wrapped at 72 chars.
- **Always suggest a commit message** right after completing each task, before doing
  anything else.
- **Always ask for approval before committing.** Never run `git commit` (including
  `--amend` and any command that creates or rewrites a commit) without an explicit yes
  in this conversation. Same for `git push`, tags, and PRs.
  - The approval must be a **separate user message that arrives after** the commit
    suggestion: end the turn with the question and do nothing else. Never propose a
    message and commit in the same turn — a question is not an approval, and neither
    is silence. If the user's last message was an instruction, not a yes, ask again.
- Staging files with `git add` is allowed as preparation, but the commit itself requires approval.

## Secrets

- Never write tokens, passwords, or API keys into tracked files (`*secrets*` is
  gitignored; keep it that way). If one is found, flag it immediately and recommend rotation.

## Repo rules

- `setup.sh` must stay idempotent (rerun-as-updater): every install block compares
  installed vs. latest and skips or upgrades. See `GLOSSARY.md` for canonical terms.
- `bash/bashrc-block.sh` is appended into the user's `~/.bashrc` between the
  `# >>> ubuntu-setup >>>` markers — keep it self-guarding and never assume user lines exist.
- Before suggesting a commit, run the CI gates locally:
  `shellcheck -S warning setup.sh tests/selftest.sh`,
  `shellcheck -S warning --exclude=SC2148,SC1090 bash/bashrc-block.sh`,
  `bash -n setup.sh bash/bashrc-block.sh tests/selftest.sh`, `tests/selftest.sh`.
