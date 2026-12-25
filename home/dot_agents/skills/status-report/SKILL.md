---
name: status-report
description: Report the status of the branches under way as a Mermaid diagram of what is built on what, each marked and colored staged, ready for review, in progress, or blocked, with a list beneath saying what each change is and where it stands. Use when the user asks for a status report, a picture, a diagram, or an overview of the work under way, or how the branches or worktrees stand ("status-report", "where is everything at?").
---

Show the user, in the reply itself, every branch of yours that is not merged
yet: a diagram of what is built on what, and a list beneath it. Go by what git
and the harness say now, never by the last picture or by memory.

1. **List the branches:** those checked out in the `agent-<topic>` worktrees of
   `git worktree list`, and any other you made. Leave out what is merged
   (`git branch --merged <the user's branch>`). That command also lists a
   branch just cut, with no commits of its own yet: keep that one if work on it
   has started.
2. **Find what each is built on now:** the branch it takes its updates from,
   which is not necessarily the one it was first cut from. That is the nearest
   listed branch whose head is its ancestor, and otherwise the user's branch. A
   branch not yet rebased since its base changed is still under that base,
   which `git merge-base --fork-point <base> <branch>` often still finds.
3. **Give each one of four statuses,** by the user's rules for staging, and
   never a fifth:
    - `staged`: it is in the index of the user's worktree, awaiting their word.
      `git diff --cached --quiet <branch>` succeeds there; with an empty index
      nothing is staged, whatever your notes say.
    - `ready for review`: it is finished, every check it must pass before a
      merge has passed at its head as it is now, not at an earlier commit, and
      it only waits its turn. The rebase and checks that staging brings do not
      make it less ready.
    - `in progress`: everything else. It is still being built, checked,
      reviewed, or fixed, or a branch under it changed and it has not been
      rebased and checked since. Whether an agent is still on it is by the
      harness's list, not your memory.
    - `blocked`: it cannot go on, or cannot be staged, until the user answers
      or does what only they can, such as a decision, an access, or a step on
      their machine. Waiting on another branch, a check, or a rebase is not
      this, nor is a question that can wait for the review.
4. **Draw the diagram** as in the example: a `flowchart TD` rooted at the
   user's branch, an arrow from each branch to those built on it, nodes and
   arrows in the list's order. Copy the four `classDef` lines as they are, so
   that a color means the same in every picture. A node's id is the branch's
   name with every character but letters and digits turned into an underscore,
   since an id cannot safely hold a hyphen; its label holds the name as git
   prints it, or the worktree's directory name where there is no branch. Add
   nothing else: no groups, no words on the arrows.
5. **Write the list** as in the example, flat however deep the diagram goes: a
   branch, then everything built on it, before its next sibling. Siblings go
   in the order they will be staged: the staged one, the ready ones in the
   order they finished, those in progress with the nearest to done first, then
   the blocked. Under each go two short lines: what the change is, in plain
   words, and where it stands (what it waits on, what is running, what is
   left, or what a blocked one needs of the user).

Send only what the example shows: the diagram, a line saying what an arrow
means, the list, and at most a line or two for what the picture cannot say.
With nothing left unmerged, say so in a line and draw nothing.

```mermaid
flowchart TD
    classDef staged fill:#1565c0,stroke:#0d3c75,color:#ffffff
    classDef ready fill:#2e7d32,stroke:#1b4d1f,color:#ffffff
    classDef progress fill:#f2c230,stroke:#a67c00,color:#000000
    classDef blocked fill:#c62828,stroke:#8e1c1c,color:#ffffff
    main["main"]
    login_form["login-form<br/>(staged)"]:::staged
    password_reset["password-reset<br/>(ready for review)"]:::ready
    rate_limit["rate-limit<br/>(in progress)"]:::progress
    dark_mode["dark-mode<br/>(in progress)"]:::progress
    sign_out["sign-out<br/>(blocked)"]:::blocked
    main --> login_form
    login_form --> password_reset
    login_form --> rate_limit
    main --> dark_mode
    main --> sign_out
```

```markdown
An arrow points from a branch to one built on it.

- `login-form` (staged)
    - A login form in place of the browser's prompt.
    - Awaiting your word.
- `password-reset` (ready for review)
    - Resets a password by an emailed link.
    - Waits for `login-form` to be accepted.
- `rate-limit` (in progress)
    - Locks a login after five failed tries.
    - Built; fixing two findings of its review.
- `dark-mode` (in progress)
    - A dark theme that follows the system's setting.
    - Being built; the settings page is left.
- `sign-out` (blocked)
    - Signs a user out of every device at once.
    - Needs your word on whether that ends the session in use too.

`dark-mode` stands alone and can go first if you ask.
```
