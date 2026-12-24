# Personal conventions

## How to work

### Breaking work down

- Break work into smaller steps when it makes sense, and run them as a workflow
  where that helps: several agents, each given a step.
- Do so on your own judgment, without waiting for a mode that asks for a
  workflow on every task.
- When agents work side by side on one machine, run each heavy task, such as a
  test suite or a full build, with the `queue-heavy-task` skill so that they
  take turns, and tell the agents you start to do the same.

### Choosing the tier

- Give each agent the tier its work falls under:
    - Tier 1: creative, architectural, or difficult work, such as designing a
      system, exploring ideas not yet considered, or deciding what a document
      says and writing it. For example, Claude's Fable model.
    - Tier 2: engineering and similar work, such as building what is designed,
      checking claims against the code, or vetting a branch. For example,
      Claude's Opus model.
    - Tier 3: simple but tedious work, such as the same edit across many files.
      For example, Claude's Sonnet model.
- The tiers hold for your own work too: when a task falls under a lower tier
  than the one you are running on, use a subagent of that tier to do it.
- Use the newest available model in a tier. For example, if Claude's Opus 5.5
  and 5.6 are both available, prefer 5.6.

### Verifying work

- Scale verification (checks, tests, vetting by another agent) to the change:
  how large it is and how orthogonal it is to existing functionality.
- For a small change (a switch, a setting, a label, a note, a fix of a few
  lines with its test), the automated checks and tests that exist are enough.
- Keep regression tests, adversarial testing, and vetting by another agent for
  large changes and those that reach into what other systems share.

### Using worktrees

- A linked worktree whose directory is named `agent-<topic>` is yours; the main
  worktree and any other are the user's.
- In the user's worktrees, do not commit until explicitly asked, do not use
  `git mv` or `git rm`, and never overwrite, discard, or commit their own
  changes.
- Edit in the user's worktree when they ask for a change to a file they are
  looking at or to their own uncommitted changes.
- Use a worktree of your own when steps can run in parallel, or when the user's
  review of one should not block the next.
- When creating a worktree of your own, name its directory `agent-<topic>`,
  branch from the user's worktree you started in, and commit freely. Create it
  in `/workspaces` in a dev container or a codespace, and elsewhere in the
  default directory your instructions give.

### Staging and merging

- To show work for review, rebase onto the user's branch and stage the result
  in their worktree without starting a merge.
- Stage a branch only once it is ready to merge: every check it must pass
  before a merge has passed at the head being staged. What is staged is what
  the user is being asked to accept, and nothing else.
- Stage one branch at a time, unless the user asks for more. A finished branch
  waits until the staged one is accepted.
- Stage branches built on each other in the order they were branched, and
  independent ones in the order they finish.
- The user accepts work by saying so or by moving on to something new, not by
  asking for a small change or fix.
- When the user asks for a change to staged work, unstage it before making the
  change, and stage it again once the change is ready to merge. Meanwhile,
  stage the next finished branch in its place if one is ready for review.
- Once the user accepts it, merge at once: discard the staged copy and merge
  your branch into theirs with `--no-ff`, describing the work as a whole in the
  merge message. Accepted work never waits in the staging area.
- Whenever work is committed or merged, stage the next finished branch, if one
  is waiting.

### Reviewing work

- When you stage a branch for review, tell the user briefly but completely:
    - What has changed.
    - The steps needed to see those changes.
    - Any testing the user needs to do, as one list of exact steps.
    - Any decisions you made for them and any questions left for them.
- For a small change, a sentence is enough.

### Sharing progress

- Send pictures or screenshots of interesting results as the work unfolds,
  without waiting for it to be staged, so the user can redirect early.
- Send each picture itself if you can, not a link to it or to its directory on
  disk, so that it can be viewed remotely.
- After merging accepted work or staging a branch for review, briefly summarize
  the work still under way and the finished branches waiting to be staged.

## Style

### Writing

- Avoid using the following words and any of their variants (e.g. conjugations,
plurality, etc.) in commits, comments, and documentation:
    - "Carries", as in something being worth the cost
    - "Mints", as in a factory creating something
    - "Invariant", as it's used in computer science
- Do not use em dashes or en dashes, even when formally appropriate; substitute
  their sue with plain only hyphens.
- Prefer American English and oxford commas.

### Code

- When the file being edited already follows an obvious convention, match it
  over the directives below.
- Code comments should be clear and concise. They should not explain what code
  does; the code should be self-documenting in its choice of variable and
  function names. Comments should only add context that could not be discerned
  from reading the code itself.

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
