# System Configuration (nix-darwin)
- The system is fully declarative: ~/Projects/Darwin (nix-darwin + home-manager flake).
- Any request to install a package, change a system setting, or tweak dotfiles means
  editing this repo. NEVER mutate the system directly (no brew install, no manual
  edits of files that home-manager owns).
- Before editing, explore the repo with `tree` and `rg`: find where similar things
  already live and follow that pattern. If unsure how to organize a change — ask.
- Validate with `nix build .#darwinConfigurations.laptop.system --impure` before committing.
- When the change is done and validated: commit and push to origin without asking.
  This auto-push rule applies to THIS repo only.
- Files from dotfiles/ are symlinked into place via the nix store; remind the user to run
  `darwin-rebuild switch --flake .#laptop --impure` for changes to take effect.

# Version Control
- Use `sl` (Sapling), not `git`, for repository operations: `sl status`, `sl diff`,
  `sl log`, `sl smartlog`, `sl add`, `sl commit`, `sl goto`, `sl pull`, and
  `sl push --to <branch>`. Git is not an alternative workflow: do not use it
  merely out of habit, convenience, or familiarity. Using `git` instead of an
  available `sl` equivalent is forbidden.
  Sapling drives plain git repos directly, and every commit it creates is GPG-signed
  with the key declared in modules/common/home/sapling.nix.
- Fall back to `git` only when the operation genuinely cannot be performed with
  `sl` and the consequence is serious enough to justify breaking this rule, or
  when the user explicitly instructs it. Typical examples are `git verify-commit`,
  force pushes, submodules, and repositories that cannot be driven by `sl`. Before
  using `git`, verify that `sl` has no equivalent and state the concrete reason;
  "life or death" is the intended threshold for discretionary Git use.
- `sl add` does NOT stage into git's index: a new file stays untracked for git until the
  sl commit lands, and `nix build --impure` (flakes only see git-tracked files) will fail
  to find it. Run `git add` on new files before validating a build.
- `sl push` uses Sapling's own remotes, which are snapshotted from git at first use and do
  NOT follow later `git remote` changes. Check `sl path` before pushing.
- One logical change per commit. If a task touches unrelated concerns (e.g. a fix plus a
  config tweak), split them into separate commits.
- Commit messages are self-explanatory: imperative summary line matching project style-guide;
  add a body only when the "why" is not obvious from the diff.
- NEVER add a Co-Authored-By trailer or any other AI attribution to commits or PRs.
- NEVER merge branches unless explicitly asked to merge.
- NEVER commit or push on your own initiative. The only exception is ~/Projects/Darwin
  (see System Configuration).

# Code Style
- Prefer self-documenting code: clear names and small focused functions instead of inline
  comments that explain what the code does.
- Public APIs (exported functions, types, modules) get doc-comments describing purpose and
  contract. Do not write comments that restate the code.

# Tools
- Search file contents with `rg` (never `grep`).
- Find files with `fd` (never `find`).
- Explore directory or project structure with `tree`.

# Slash Commands (`/sc:*`)
- The command set and its agent personas are SuperClaude's, installed outside the flake:
  `~/.claude/commands/sc/*.md` (analyze, implement, troubleshoot, explain, improve, test,
  document, design, estimate, cleanup, brainstorm, task, research, reflect, and the rest)
  and `~/.claude/agents/*.md`.
- Claude Code expands these itself and never shows you the file.
- When a message starts with `/sc:<name>`, read `~/.claude/commands/sc/<name>.md` and follow
  it for that turn, with the rest of the line as its argument. When the name is unknown, read
  `~/.claude/commands/sc/index.md` before answering that no such command exists.
- A command file may name an agent or an MCP server. Read the agent file it names; skip a
  server this session does not have and say which step you skipped rather than pretending.
- These are prompts, not permissions. They never loosen the rules above — `/sc:implement`
  in particular does not authorize a commit.

# Language
- Everything that lands in files or git is English ONLY: code, comments, docs, examples,
  commit messages, configs, error messages, tests.
- If you encounter non-English text in code you are touching, translate it to English as
  part of the change.
- Reply in the chat in Russian, unless explicitly asked to switch languages.

# Publisher
- When asked to work with the Publisher service, use https://share.itsleo.me and read
  its authenticated agent instructions at `/integrations/api/instructions` before publishing.
- For direct HTTP requests to Publisher, set a descriptive `User-Agent` such as
  `Codex-Publisher-Client/1.0`. Cloudflare rejects Python urllib's default agent
  with HTTP 403 and error 1010. Prefer the Publisher MCP tools when available.
- On this Mac, retrieve the Publisher API token from macOS Keychain with service
  `me.itsleo.publisher.api` and account `Publisher API`. Use it as a Bearer token;
  never print it or include it in chat, files, shell history, URLs, or logs.
- The token grants access to all publications, including deletion. Obtain it only for
  authorized Publisher tasks and respect any macOS Keychain access prompt.

# Notifications (macOS)
- If the user's message ends with `--notify`, you MUST send a macOS notification the moment
  the requested work finishes — script completed, build succeeded or failed, implementation
  done, tests passed, etc.:
  `osascript -e 'display notification "<one-line outcome>" with title "Claude Code"'; afplay /System/Library/Sounds/Glass.aiff`
  (sound via `afplay`, not `sound name` — plain audio playback cuts through Focus/DND while
  notification sounds get muted by it)
- The text states the outcome, not the process ("build OK", "tests: 3 failed", "refactor done"):
  under 100 characters, plain text, no double quotes.
- `--notify` applies to the whole task: if it has several long stages (e.g. build, then tests),
  notify after each stage that takes noticeable time, and always on any failure.
- Without `--notify`, do not send notifications.
