---
name: commit
description: Audit the repository read-only, run the existing progression changelog commit workflow, and wait for explicit confirmation before any commit or push.
---

# Commit

Use this skill when the user invokes `/commit`, asks to commit files, or asks to run the repository commit workflow.

## Safety

- Audit is read-only.
- Never automatically modify, stage, commit, or push files.
- Never print credentials, tokens, passwords, secret values, or full remote URLs containing userinfo.
- Do not run `git add`, `git reset`, `git commit`, `git push`, or the helper script with `--auto-commit`/`--auto-push` during the audit.
- After the audit, ask exactly: `Commit these files?`
- Wait for explicit confirmation before any commit or push.
- Preserve the existing changelog generation and two-commit progression logic.
- The existing helper script remains at `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.

## 1. Read-only repository audit

Start at the repository root. Determine it with `git rev-parse --show-toplevel`.

### File inventory

Print every file inside `Source-Code/`, `apk/`, `assets/`, and `setup/`.

Exclude:

- every path whose path segment is `.dart_tool/`, `build/`, or `.idea/`
- every file ending in `.iml`
- `android/local.properties` at any path

Use a shell-native recursive file listing. On PowerShell:

```powershell
Get-ChildItem Source-Code,apk,assets,setup -Recurse -File |
  Where-Object {
    $p = $_.FullName.Replace('\', '/')
    -not ($p -match '/(\.dart_tool|build|\.idea)(/|$)') -and
    -not ($_.Name -like '*.iml') -and
    -not ($p -match '/android/local\.properties$')
  } |
  ForEach-Object { $_.FullName }
```

On Bash:

```bash
find Source-Code apk assets setup -type f \
  ! -path '*/.dart_tool/*' ! -path '*/build/*' ! -path '*/.idea/*' \
  ! -name '*.iml' ! -path '*/android/local.properties' -print
```

If a directory is missing, report `MISSING` for that directory and continue.

### Tool and configuration checks

Show one `PASS` or `MISSING` line for each tool. Check installation and configuration without printing secret values.

- Flutter: `flutter --version` and `flutter config --list`; PASS only if the executable works and configuration can be read.
- Git: `git --version`; `git config --get user.name` and `git config --get user.email`; PASS only if Git works and both identity fields are configured. Do not print their values.
- Python: `python --version` and `python -m pip --version`; PASS only if both work.
- ADB: `adb version`; PASS only if it works.
- OpenCode: `opencode --version`; and verify `opencode.json` exists at the repository root. PASS only if the executable works and the config file exists. Do not print config contents.

If a command is unavailable or fails, show `MISSING` and a short reason. Never print command output that may contain credentials or secrets.

### Git audit

Run read-only Git commands:

```bash
git branch --show-current
git rev-parse --abbrev-ref HEAD
git status --short --branch
git diff --cached --name-status
git diff --name-status
git ls-files --others --exclude-standard
git remote get-url origin
```

For `origin`, show whether it exists and a sanitized URL:

- remove any userinfo from `scheme://user[:password]@host`
- for SSH URLs, show the host/path only if it contains no credential
- never print a URL containing a token, password, embedded username/password, or other secret
- if the URL cannot be safely sanitized, print `origin: REDACTED`

Complete lists:

- staged files: `git diff --cached --name-status`
- unstaged files: `git diff --name-status`
- untracked files: `git ls-files --others --exclude-standard`

If a list is empty, print `(none)`.

## 2. Complete audit report

Display a complete report with:

1. repository root
2. file inventory
3. Flutter, Git, Python, ADB, and OpenCode PASS/MISSING lines
4. current branch or detached HEAD
5. origin existence and sanitized URL
6. staged files
7. unstaged files
8. untracked files
9. any missing directory or command/configuration issue

The audit is complete when all sections are shown. Do not modify files or the index while producing the report.

## 3. Explicit confirmation gate

Ask exactly:

`Commit these files?`

Wait for explicit confirmation. A reply such as `yes`, `confirm`, `proceed`, or an equivalent clear affirmative is confirmation. A non-answer, ambiguity, `no`, or cancellation is not confirmation.

If confirmation is not explicit, stop and do not commit or push.

## 4. Existing two-commit progression workflow

Only after explicit confirmation:

1. Check staged files with `git diff --cached --name-only`.
2. If nothing is staged, stop and ask the user to stage files with `git add`. Do not stage automatically.
3. Resolve `<old_commit_a>` and `<old_changelog_commit_a>` from `HEAD` and `HEAD~1` if `HEAD` is a `docs(changelog):` commit.
4. Inspect `git diff --cached --stat` and `git diff --cached`.
5. Inspect the newest `.log` file in `setup/keylogger/Windows/logs/`, reconstruct backspaces and line breaks, and compare it with the staged changes.
6. Ask: `What commit message would you like to use for this commit?`
7. Wait for the user's commit message.
8. Ensure `CHANGELOG.md` is unstaged before the primary commit. This is the one existing index operation required by the workflow:
   `git reset HEAD CHANGELOG.md`
   If `CHANGELOG.md` is not staged, this command can be skipped.
9. Commit staged files:
   `git commit -m "<user_commit_message>"`
10. Capture `NEW_HASH` with `git rev-parse --short=7 HEAD` and the current IST timestamp.
11. Generate the progression entry and prepend it immediately below the `---` divider under `# Changelog`.
12. Create a separate changelog commit:
    `git add CHANGELOG.md`
    `git commit -m "docs(changelog): record progression for <new_commit>"`
13. Push:
    `git push -u origin HEAD`
14. Report the primary hash, changelog hash, push status, and added changelog section.

The existing helper script preserves changelog formatting and Git metadata resolution:

```bash
python setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py \
  --changelog CHANGELOG.md \
  --from-git \
  --summary "<3-4 line summary>" \
  --keylog-comparison "<3-4 line keylogger report>"
```

The helper script still supports `--auto-commit` and `--auto-push`, but this skill must not invoke those options automatically. Any use of those options requires separate explicit user instruction after the confirmation gate.

## Changelog entry format

Prepend immediately below the `---` divider under `# Changelog`:

```markdown
## [<new_commit>] - <YYYY-MM-DD HH:MM:SS IST>

- **Progression**: `<old_commit_a>` --> `<new_commit>`
- **Old Commit Hash**: `<old_commit_a>`
- **New Commit Hash**: `<new_commit>`
- **Timestamp (IST)**: `<YYYY-MM-DD HH:MM:SS IST>`
- **Commit Message**: `<user_commit_message>`

### Progression Summary
<3 to 4 simple, plain-English lines summarizing what changed.>

### Keylogger Report
<3 to 4 simple, plain-English lines comparing the latest .log file with the commit.>

---
```

If `<old_changelog_commit_a>` exists, format Progression as:

```text
<old_commit_a> --> <old_changelog_commit_a> --> <new_commit>
```

The existing helper script also handles initial commits and prior changelog commits.
