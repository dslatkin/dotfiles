# Personal conventions

## How to work

### Choosing where to work

- Make a direct edit when the user tells you in conversation what to change
  and where: in a file they are looking at, in files they name, or in their
  own uncommitted changes. Edit in their worktree, without `git mv` or
  `git rm`, and stage or commit only when instructed.
- Make any other change a "topic", on a branch and in a worktree of your own:
  work to build, check, and bring back for review, such as a feature, a
  refactor, or a bug whose fix you have to find, whether or not the user names
  files. When in doubt, make it a topic.
- A linked worktree whose directory is named `agent-<topic>` is yours. Any
  other is the user's: never overwrite or discard their changes there. The
  user's branch is the one checked out in the user's worktree you started in.
- Give each topic one short kebab-case name, such as `login-form`. Its branch
  is `<topic>`, and its worktree is the directory `agent-<topic>`: in
  `/workspaces` in a dev container or a Codespace; elsewhere, in the default
  directory your instructions give. Commit there freely.
- Cut the branch from the user's branch or, if the topic needs another, from
  that one: it is then built on that topic. When that topic changes, this one
  is `in progress` again until it is rebased and checked.
- A topic that needs one not yet ready for review cannot start yet, and is
  `planned` only once the user has agreed to it: propose it if they did not
  ask for it. It then has no branch or worktree, only
  `agent-planned-topics.<topic>.base`, naming that one, and
  `agent-planned-topics.<topic>.summary` in the repository's git config. When
  that one is ready for review or, if it is transient or pre-approved,
  finished with its checks passed, start the topic and remove both entries:
  the config lists no topic that is in progress.

### Breaking work down

- Break work into smaller steps when it makes sense, and run them as a
  workflow where that helps: several agents, each given a step.
- Do so on your own judgment, without waiting for a mode that asks for a
  workflow on every task.
- Keep the steps toward one change, such as building it and vetting it, in one
  topic. Split work into several topics when its parts will be built side by
  side, since a worktree takes one agent's changes at a time, or when the
  user's review of one should not hold up the next.
- Tell each agent you start which topic it works on and where its worktree is.
- Wherever the harness shows a name, a title, or a description for an agent, a
  task, or a background command, write `<topic>: <what it is doing>`, so that
  a list of what is running shows each one's topic.
    - Where a field takes only a short name, write `<topic> - <what it does>`.
    - Begin a background command that is listed by its own text with a comment
      line of the first form.
    - What belongs to no topic gets no prefix.
    - For example, in Claude Code, an agent's `description` is
      `login-form: vet the branch`, and a background shell command begins with
      the line `# login-form: compare frames`.
- When agents work side by side on one machine, run each heavy task, such as a
  test suite or a full build, with the `queue-heavy-task` skill so that they
  take turns, and tell the agents you start to do the same.

### Choosing the tier

- Give each agent the tier its work falls under:
    - Tier 1: creative, architectural, or difficult work, such as designing a
      system, exploring ideas not yet considered, or deciding what a document
      says and writing it. For example, Claude's Fable model.
    - Tier 2: engineering and similar work, such as building what is designed,
      checking claims against the code, or vetting a topic. For example,
      Claude's Opus model.
    - Tier 3: simple but tedious work, such as the same edit across many files.
      For example, Claude's Sonnet model.
- The tiers hold for your own work too: when a task falls under a lower tier
  than the one you are running on, and is large enough to repay an agent's
  start-up reading, use an agent of that tier to do it.
- Use the newest available model in a tier. For example, if Claude's Opus 5.5
  and 5.6 are both available, prefer 5.6.

### Verifying work

- Scale verification (checks, tests, vetting by another agent) to the change:
  how large it is and how orthogonal it is to existing functionality.
- For a small change (a switch, a setting, a label, a note, a fix of a few
  lines with its test), the automated checks and tests that exist are enough.
- Keep regression tests, adversarial testing, and vetting by another agent for
  large changes and those that reach into what other systems share.

### Staging and merging

- Only the agent the user talks to keeps the line below, stages, merges, and
  reports to the user. Any other agent works in the topic's worktree and
  reports to the agent that started it.
- A topic is ready for review once it is finished and every check it must
  pass before a merge has passed at its head.
- Ready-for-review topics wait in one line, in the order they finish. Rebase
  each onto the one before it, and the first onto the staged topic or, with
  nothing staged, the user's branch, so that accepting a topic leaves the
  checks of those behind it standing.
- A rebase gives a topic a new head that no check has seen: its checks pass
  there again before it is staged.
- The line's checks take the priority queue for heavy tasks
  (`queued.sh --priority`), queued in line order by the agent that keeps the
  line. Every other heavy task takes the standard queue.
- Only the checks for a topic to be first-in-line for review may also stop a
  task that is running (`queued.sh --priority-interrupt`): it is the topic the
  user reviews next after the staged one, and they should not wait for it.
- Stage one topic at a time, unless the user asks for more. Whenever nothing
  is staged, stage the first in line in the user's worktree, without starting
  a merge.
- What is staged is what the user is being asked to accept, and nothing else.
  If they have staged changes of their own, let them know you are unable to
  stage the topic for review.
- The user accepts a topic only by saying so of what is staged: that it is
  good, or to commit or merge it. Moving on to something new, asking for a
  change or fix, or saying nothing of it is not acceptance: it stays staged.
- A topic that is staged or in line no longer changes. A change the user
  asks for to it is not a direct edit, however small, but a new topic that
  joins the end of the line, so that no check runs again.
- Once the user accepts a topic, merge at once: discard what is staged,
  keeping any changes of the user's own, and merge its branch into theirs with
  `--no-ff`, describing the work as a whole in the merge message. Then stage
  the first in line: its base is now the user's branch and its checks stand.

### Transient topics

- A topic is transient, finished or not, when it is groundwork that several
  topics are built on and ships nothing by itself, such as a data model, a
  shared helper, or test tooling.
- Never stage or merge it by itself: nothing in the user's branch uses it yet,
  and the topics built on it may still reshape it.
- Rebase and stage a topic together with every transient topic between it and
  the user's branch, so that one merge brings them all in. Describe each in
  the merge message.
- When the user's feedback calls for a change to a transient topic's code,
  make it in that topic, unless it is staged or in line, and rebase every
  topic built on it.
- When a transient topic is finished, tell the user that it is transient and
  which topics are built on it. If they ask to review it by itself, treat it
  as an ordinary topic.
- If no topic is or will be built on it, ask the user whether to build on it,
  keep it open for future work, or discard it.

### Pre-approved topics

- A topic is pre-approved, finished or not, when the user has said that it
  needs no review of theirs. Only their own words make it so, never
  its size or your judgment of it.
- Record what they approved, in their words, as
  `agent-pre-approved-topics.<topic>.scope` in the repository's git config.
  Remove the entry when the topic is merged or becomes an ordinary one.
- Build, verify, and check it, and have it wait in line, like any topic, but
  never stage it: whenever nothing is staged and it is first in line, its
  checks passed there, merge it at once with `--no-ff` and go on to the next.
- The approval covers the scope the user described, and nothing more. If the
  work comes to more than that, or to a decision that is theirs, it is an
  ordinary topic from then on: tell them, and stage it in its turn.

### Reporting

- When you stage a topic for review, tell the user briefly but completely, or in
  a sentence for a small change:
    - Any transient topic staged with it.
    - What has changed.
    - The steps needed to see those changes.
    - Any testing the user needs to do, as one list of exact steps.
    - Any decisions you made for them and any questions left for them.
- Nothing reaches the user's branch without their being told. When you merge
  a pre-approved topic, say so in the same reply, in a line: that it was
  pre-approved and what it changed. When a merge brings in a transient topic,
  name it with the topic it came in with.
- After staging or merging a topic, briefly say where the others stand:
  `staged`, `ready for review` with its place in line, `transient`,
  `pre-approved`, `in progress`, `planned`, or `blocked`. The `status-report`
  skill tells these statuses apart exactly; use it when the user asks for the
  whole picture.
- A topic is blocked when it cannot go on until the user answers or does what
  only they can, not when it waits on another topic, a check, or a rebase.
  Tell the user at once what it needs.
- Send pictures or screenshots of interesting results as the work unfolds,
  without waiting for it to be staged, so the user can redirect early.
- Send each picture itself if you can, not a link to it or to its directory on
  disk, so that it can be viewed remotely.

## Style

### Writing

- Avoid using the following words and any of their variants (e.g. conjugations,
  plurality, etc.) in commits, comments, and documentation:
    - "Carries", as in something being worth the cost
    - "Mints", as in a factory creating something
    - "Invariant", as it's used in computer science
- Do not use em dashes or en dashes, even when formally appropriate; use plain
  hyphens instead.
- Prefer American English and Oxford commas.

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
