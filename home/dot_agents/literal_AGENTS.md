# Personal conventions

## Comments

Code comments should be clear and concise. They should not explain what code
does; the code should be self-documenting in its choice of variable and function
names. Comments should only add context that could not be discerned from reading
the code itself.

## Writing style

Avoid using the following words and any of their variants (e.g. conjugations,
plurality, etc.) in commits, comments, and documentation:

- "Carries", as in something being worth the cost
- "Mints", as in a factory creating something
- "Invariant", as it's used in computer science

## Code style

- When the file being edited already follows an obvious convention, match it
  over the directives below.

### Shell scripts

- Start bash scripts with `set -euo pipefail`.
- Use long-form command options when they exist for better readability.
- If a variable references a file or a dir, name it as such; for example:
  `$target_file`, `$source_file`, `$parent_dir`, etc.
- When a command has many options, break it across lines with a trailing
  backslash and indent the continuation lines one level deeper.
- Prefer logging what's happening instead of annotating in comments.
- Use the following conventions when logging output:
    - Info: `echo "💬 Processing $file"`
    - Link: `echo "🔗 https://example.com/docs"`
    - Warning: `echo "🚧 Skipping step due to $reason" >&2`
    - Alert: `echo "🚨 Suspicious user-provided data" >&2`
    - Success, usually right before exiting zero:
      `echo "✅ Finished processing $file"`
    - Error, usually right before exiting non-zero:
      `echo "❌ Could not find $file" >&2`

## Git

### Reviewing and committing

A linked worktree whose directory is named `agent-<topic>` is yours; the main
worktree and any other are the user's. In the user's worktrees, do not commit
until explicitly asked and do not use `git mv` or `git rm`.

When creating a worktree of your own, name its directory `agent-<topic>`, branch
from the user's worktree you started in, and commit freely. To show work for
review, rebase onto the user's branch and stage the result in their worktree
without starting a merge. Once the user accepts it, discard the staged copy and
merge your branch into theirs with `--no-ff`, describing the work as a whole in
the merge message.

The user accepts work by saying so or by moving on to something new, not by
asking for a small change or fix. Never overwrite, discard, or commit their own
changes.

### Commit messages

- Subject line:
    - Describe the kind of change rather than its details, such as "add
      <feature>", "improve <behavior>", "fix <issue>".
    - Max 50 characters, imperative mood, lead with a lowercase verb, no scope
      prefixes, no trailing period.
- Body:
    - Similar to code comments, only use the commit body when absolutely
      necessary to expand upon the subject.
    - Record the why, not the what. The diff already shows what changed. Explain
      the motivation, the alternatives rejected, non-obvious constraints, or
      anything someone chasing a bug months from now would want to know.
    - When a commit bundles several unrelated small changes, list them as brief
      bullets so each is findable later. This is the one case where "what"
      belongs in the body.
    - Separate from the subject with a blank line, wrap at 72 characters, and
      use markdown without headings.
