---
name: resume-at
description: Keep working, and set a wake-up at a clock time that restarts whatever was interrupted by then, with a background sleep the user can see and stop. Use when the user wants work that may be cut off, for example by a usage limit, picked up again at a time without pausing now ("resume-at 11:15 PM PT").
---

Go on working, and set a wake-up at the time the user gave with this skill that
restarts by itself whatever was interrupted before then.

1. **The time zone is the one stated with the time, and no other.** The user
   travels and the machine's clock is often UTC, so if no zone was given, ask
   before doing anything else; never infer it. Convert with an IANA name
   (`TZ=America/Los_Angeles date -d "today 11:15 PM" +%s`) and check that the
   name exists under `/usr/share/zoneinfo/`: `date` reads an unknown zone as UTC
   without saying so. A time already past means tomorrow's.
2. **Stop nothing:** the work under way goes on, and no new copy of it is
   started.
3. **Wake with a `sleep` in a background shell command** whose ending wakes you
   in this conversation. It must spend no usage while it waits, or the limit
   that stops the work stops it too: a plain command, never a subagent, a
   workflow, a loop or a scheduled prompt. Name or describe it so the user can
   find it where this harness lists background tasks (`/tasks` in Claude Code):
   "Resume interrupted work at 11:15 PM PST (07:15 UTC)". If one of these is
   already waiting, stop it and start this one. If nothing here can wake you
   when a background command ends, say that it cannot be done here.
4. **Say** the time on their clock and in UTC, and that stopping the sleep
   cancels the wake-up. Then carry on with the work.

When the sleep runs to its end, look at every background job you started and at
the step you were on yourself. Restart without asking what was cut off or
failed, from where it stopped where the harness can; leave alone what is still
running or finished; and if nothing was interrupted, say so in a line and go on
as you were. If the sleep was stopped early, the user canceled: do nothing.
