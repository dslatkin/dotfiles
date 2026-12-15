---
name: wait-until
description: Pause work until a clock time, then resume it in the sameconversation, with a background sleep the user can see and stop. Use when the user asks to pause or wait until a time, for example until their usage window resets ("wait-until 6:15 PM PT").
---

Pause work now and resume it by yourself at the time the user gave with this
skill.

1. **The time zone is the one stated with the time, and no other.** The user
   travels and the machine's clock is often UTC, so if no zone was given, ask
   before doing anything else; never infer it. Convert with an IANA name
   (`TZ=America/Los_Angeles date -d "today 6:15 PM" +%s`) and check that the
   name exists under `/usr/share/zoneinfo/`: `date` reads an unknown zone as UTC
   without saying so. A time already past means tomorrow's.
2. **Stop what spends usage:** subagents, workflows and anything else running on
   your behalf, after noting what it takes to resume each.
3. **Wait with a `sleep` in a background shell command** whose ending wakes you
   in this conversation. Name or describe it so the user can find it where this
   harness lists background tasks (`/tasks` in Claude Code): "Wait until 6:15 PM
   PST (02:15 UTC), then resume work". Do not use a scheduler the user cannot
   see there. If nothing here can wake you when a command ends, run the sleep in
   the foreground if its time limit allows, and otherwise say that it cannot be
   done here.
4. **Say** the time on their clock and in UTC, what was stopped, and that
   stopping the sleep cancels the restart. Then end the turn.

When the sleep runs to its end, resume without asking: restart what was stopped,
from where it left off where the harness can, and carry on. If the sleep was
stopped early, the user canceled: do not resume until they say.
