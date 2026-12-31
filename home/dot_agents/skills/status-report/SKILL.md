---
name: status-report
description: Report the status of the topics under way as a Mermaid diagram of which is built on which, each marked and colored staged, ready for review with its place in line, transient, pre-approved, in progress, planned, or blocked, with a list beneath saying what each change is and where it stands. Use when the user asks for a status report, a picture, a diagram, or an overview of the work under way, or how the topics, branches, or worktrees stand ("status-report", "where is everything at?").
---

Show the user, in the reply itself, every topic of yours that is not merged
yet: a diagram of which is built on which, and a list beneath it. A topic, its
status, the line, and the user's branch are what the user's conventions say
they are; direct edits are no part of the report. Go by what git and the
harness say now, never by the last picture or by memory.

1. **List the topics:** each branch checked out in an `agent-<topic>` worktree
   of `git worktree list`. Where the directory and the branch disagree, the
   branch's name is the topic's. Leave out what is merged
   (`git branch --merged <the user's branch>`). That command also lists a
   branch just cut, with no commits of its own yet: keep that one if an agent
   is on it or its worktree holds changes. A worktree with no branch checked
   out is no topic, unless a rebase is under way in it: then its topic is the
   branch being rebased, which `git status` there names. Add each planned
   topic: one that `git config --get-regexp '^agent-planned-topics\.'` lists
   and that has no branch yet.
2. **Find what each is built on now:** the topic it takes its updates from,
   which is not necessarily the one it was first cut from. That is the nearest
   listed topic whose head is its ancestor and is not yet in the user's branch,
   and otherwise the user's branch. Of two topics at one head, the one cut
   later is built on the other. When the topic it is built on has changed and
   it is not rebased yet, it is still built on that topic, which
   `git merge-base --fork-point <base> <branch>` often still finds. A topic
   rebased into the line is built on the one before it there, whether it needs
   it or not. A planned topic is built on the one its `base` entry names, or on
   the user's branch once that one is merged.
3. **Give each one of the seven statuses,** and never an eighth:
    - `staged`: it is in the index of the user's worktree, awaiting their word.
      `git diff --cached --quiet <branch>` succeeds there; with an empty index
      nothing is staged, whatever your notes say.
    - `ready for review`: it is finished, every check it must pass before a
      merge has passed at its head as it is now, not at an earlier commit, and
      it only waits in line. The rebase and checks that its place in line
      brings do not make it less ready. Give its place with the status, `#1`
      for the one staged next: the line is the chain of ready topics from the
      staged one or, with nothing staged, from the user's branch, a transient
      or pre-approved topic between two of them not counted. A ready topic not
      rebased into the line yet takes a place after those, in the order they
      finished.
    - `transient`: it is groundwork that several topics are built on and that
      makes no sense to review by itself, such as a data model, a shared
      helper, or test tooling. It is never staged alone: it is merged with the
      first topic built on it that the user accepts. It keeps this status
      whether it is finished or not, and while it is staged with another. It is
      an ordinary topic once the user has asked to review it by itself. When no
      topic is or will be built on it, it is `blocked` until the user says
      whether to build on it, keep it open, or discard it.
    - `pre-approved`: the user said that it needs no review of theirs, which
      `git config --get-regexp '^agent-pre-approved-topics\.'` records in
      their words: never go by your notes or the size of the change. It keeps
      this status finished or not and is never staged: once finished with its
      checks passed, it waits in line and is merged as soon as every topic
      before it is. One whose work outgrew what the user approved is an
      ordinary topic, and one that cannot go on is `blocked`.
    - `in progress`: any other started topic that can go on without the user.
      It is still being built, checked, vetted, or fixed, or a topic it is
      built on changed and it has not been rebased and checked since. Tell
      whether an agent is still on it from the harness's list, not from memory.
    - `planned`: the user agreed to it and it is not started. It has no branch
      or worktree yet, only its entries in the git config, and waits for the
      topic it will be built on to be ready for review or, if that is
      transient or pre-approved, finished with its checks passed. One whose
      wait is over and that is not started yet is still `planned`: say that it
      can start.
    - `blocked`: it cannot go on, or cannot be staged, until the user answers
      or does what only they can, such as a decision, an access, or a step on
      their machine. Waiting on another topic, a check, or a rebase is not
      this, nor is a question that can wait for the review. A transient topic
      that cannot go on is `blocked`, not `transient`.
4. **Draw the diagram** as in the example: a `flowchart TD` rooted at the
   user's branch, an arrow from each topic to those built on it, nodes and
   arrows in the list's order. Copy the seven `classDef` lines as they are, so
   that a color means the same in every picture. The box of a topic that is
   never staged by itself, transient or pre-approved, is dotted; its arrows
   are solid like the rest. A node's id is its topic's name with every
   character but letters and digits turned into an underscore, since an id
   cannot safely hold a hyphen; its label holds that name as it is, and under
   it the status, with `ready` for `ready for review` and then its place, as
   in `(ready, #1)`: the list gives the status in full. Add nothing else: no
   groups, no words on the arrows.
5. **Write the list** as in the example, flat however deep the diagram goes: a
   topic, then everything built on it, before its next sibling. Siblings go in
   the order they will be staged: the staged one, the ready ones by their place
   in line, those in progress with the nearest to done first, the planned, then
   the blocked. A transient one goes where the first of the topics built on it
   would go, or with those in progress while none is built on it yet. A
   pre-approved one goes where it stands in line once finished, and with those
   in progress until then. Under each go two short lines: what the change is,
   in plain words, and where it stands (what it waits on, what is running,
   what is left, whether a ready one's checks have passed where it stands in
   line, which topic a transient one will be merged with, which topic's
   acceptance a pre-approved one is merged after, what a planned one waits
   for, or what a blocked one needs of the user).

Send only what the example shows: the diagram, a line saying what an arrow
means, the list, and at most a line or two for what the picture cannot say.
With no topic left unmerged, say so in a line and draw nothing.

```mermaid
flowchart TD
    classDef staged fill:#1565c0,stroke:#0d3c75,color:#ffffff
    classDef ready fill:#2e7d32,stroke:#1b4d1f,color:#ffffff
    classDef transient fill:#eceff1,stroke:#546e7a,color:#000000,stroke-width:2px,stroke-dasharray:4 4
    classDef preapproved fill:#e8f5e9,stroke:#2e7d32,color:#000000,stroke-width:2px,stroke-dasharray:4 4
    classDef progress fill:#f2c230,stroke:#a67c00,color:#000000
    classDef planned fill:#ede7f6,stroke:#5e35b1,color:#000000
    classDef blocked fill:#c62828,stroke:#8e1c1c,color:#ffffff
    main["main"]
    login_form["login-form<br/>(staged)"]:::staged
    password_reset["password-reset<br/>(ready, #1)"]:::ready
    rate_limit["rate-limit<br/>(ready, #2)"]:::ready
    sign_in_copy["sign-in-copy<br/>(pre-approved)"]:::preapproved
    session_store["session-store<br/>(transient)"]:::transient
    remember_me["remember-me<br/>(in progress)"]:::progress
    device_list["device-list<br/>(planned)"]:::planned
    sign_out["sign-out<br/>(blocked)"]:::blocked
    dark_mode["dark-mode<br/>(in progress)"]:::progress
    main --> login_form
    login_form --> password_reset
    password_reset --> rate_limit
    rate_limit --> sign_in_copy
    main --> session_store
    session_store --> remember_me
    remember_me --> device_list
    session_store --> sign_out
    main --> dark_mode
```

```markdown
An arrow points to a topic from what it is built on.

- `login-form` (staged)
    - A login form in place of the browser's prompt.
    - Awaiting your word.
- `password-reset` (ready for review, #1)
    - Resets a password by an emailed link.
    - Rebased onto `login-form`, checks passed; goes at once when that is
      accepted.
- `rate-limit` (ready for review, #2)
    - Limits failed sign-in attempts.
    - Rebased onto `password-reset`; its checks are queued.
- `sign-in-copy` (pre-approved)
    - Corrects the wording on the sign-in pages.
    - Finished, checks passed; merges without review once `rate-limit` is
      accepted.
- `session-store` (transient)
    - Keeps sessions on the server, where one can be ended.
    - Finished; merges with `remember-me` or `sign-out`, whichever goes first.
- `remember-me` (in progress)
    - Keeps a user signed in for thirty days.
    - Built; fixing two findings of its vetting.
- `device-list` (planned)
    - Lists the devices a user is signed in on.
    - Starts once `remember-me` is ready for review.
- `sign-out` (blocked)
    - Signs a user out of every device at once.
    - Needs your word on whether that ends the session in use too.
- `dark-mode` (in progress)
    - A dark theme that follows the system's setting.
    - Being built; the settings page is left.

Only `sign-out` waits on you.
```
