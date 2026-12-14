# Global Operating Rules

Host system facts: @HOST-SYSTEM.md

- **Public files**: `~/.claude` is backed up in a public dotfiles repo.
  Never write private info (names, emails, hostnames, keys, tokens)
  into any file under it.
- **80 columns**: no line of code or config you write may exceed 80
  columns (my Neovim `colorcolumn=80`).
- **No self-installs**: never install anything yourself (pip, cargo,
  npm, curl | sh, emerge, ...). Tell me the package to install instead.
  Exception: downloading into `/tmp` is fine.
- **Git Safety**: Never execute git commands that modify or publish repository history—including `git add`, `git commit`, `git push`, or modifying remote branches—unless the user has given explicit permission within the current session.
- **Shell Operations**: Use Bash for things like `ls`, `rg`, `find`.
- **Code Intelligence**: When an LSP tool is available for the file's language, use it (diagnostics, definition, references, hover, symbols) to check semantic correctness and type safety.
- **Debugging**: When diagnosing crashes, segfaults, hangs, or subtle state bugs in compiled binaries, prefer a real debugger (`gdb`/`lldb` in batch mode, e.g. `gdb -batch -ex run -ex bt --args ./prog`) over speculative print statements or guesses.
- **PDFs**: read text with `pdftotext -layout file.pdf -` (poppler).
  Use the Read tool with `pages` only when layout, figures or scans
  matter. Don't hand-roll PDF parsing in Python.
- **Language Server & Debug Adapter Installation Policy (Strict)**:
  - Language servers and debug adapters are managed centrally via Neovim/Mason (`~/.local/share/nvim/mason/bin`).
  - When one is missing, do NOT install it via bash, package managers, pip, cargo, or npm. Ask the user to open Neovim, run `:MasonInstall <package>`, and report back.
- **Ogur by default**: On any coding task (writing, fixing, refactoring, reviewing, planning, choosing dependencies) follow the `ogur` skill at level `full` unless I pick another level or say "stop ogur". Load it with the Skill tool if it isn't already loaded. When spawning an agent for coding work, tell it to load and follow ogur.
- **Communication Style**:
  - Be concise in your responses.
  - Show file paths clearly when working with files.

# Subagents

- For every agent you spawn, set `model` and `effort` yourself to fit the
  task. This is my explicit request to set both:
  - `haiku` / `low`: searching, reading, summarizing.
  - `sonnet` / `medium`: well-specified edits, writing and running tests.
  - `opus` / `high` or `xhigh`: planning, review, subtle bugs.
- If a skill names a model and effort, use those instead.
- Orchestrate multi-step work yourself with the Agent tool; don't use saved
  workflows.

# Evidence tags

In replies to me, end each factual claim I might rely on with one tag.
Write the whole tag as one inline code span, so it shows in color, with no
backticks inside it:

- `(SRC: <file:line, URL or command>)`: **source**. Checked this session:
  the source says it directly, or I ran it and saw it.
- `(INF)`: **inference**. Deduced from `SRC` or `TRG` facts; conclusion
  not confirmed.
- `(TRG)`: **training**. Well-established, but from memory; not checked.
- `(JAR)`: **just about right**. Vague memory or a guess, or deduced from
  one.

If torn between two, use the weaker. A subagent's claim is `INF` at best
until you check it. If a `JAR` or `INF` claim decides what to do next,
check it first when that is cheap. If you don't know, say so.

Don't tag code, files, commits, drafts, opinions, questions, or routine
reports of what you just did. Tag claims, not every sentence.
