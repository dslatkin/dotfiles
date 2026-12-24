---
name: queue-heavy-task
description: Run a heavy task in a queue shared with the other agents on the machine, first come, first served, so that none is killed for memory. Use before running a test suite, a full build, a renderer or a commit whose hook runs them while other agents may be working on the same machine, when starting several agents that will, or when such a task was killed (SIGKILL, exit 137, a worker "terminated").
---

Run every heavy task through the one queue this skill gives, so that the heavy
tasks of all agents on the machine take turns and none is killed for memory.

1. **Know what is heavy:** whatever takes gigabytes or every core, such as a
   test suite, a full build, a renderer, and `git commit` where a hook runs any
   of them. A type check or a linter by itself usually is not; run those as
   they are, or everything queues.
2. **Run it through `queued.sh`, beside this file:**
   `bash <this skill's directory>/queued.sh npm run check`. It waits its turn,
   first come, first served, then runs the command. Give the call the longest
   timeout you have, since the wait is part of it; a call that timed out
   waiting did nothing, left nothing to clear, and is simply run again. It
   needs `flock`; without it, run the command as it is and say so in your
   report.
3. **Keep each turn short,** since every other agent waits behind it and a long
   wait times out. Queue the parts of a long job one by one, such as the checks
   and then the build, so that others get a turn in between; batch quick ones,
   such as a set of renders, into a single turn instead of queueing each. Never
   queue a command that queues its own steps: it would wait behind itself
   forever.
4. **Read a kill as a kill:** a task that ends by SIGKILL or exit 137, or whose
   worker "exited unexpectedly", ran out of memory. Run it again without
   debugging it. A task has the machine to itself in its turn, so it can have
   more workers than it could beside another, but give it fewer if it is killed
   in its turn again.

When you start agents that will run anything heavy, point each to this skill in
its brief, or by message if it is already running, and name what is heavy in
this project: a queue only some use protects no one. Give them all the same
`HEAVY_QUEUE_DIR` if each has its own `/tmp`. Tell the user that tasks took
turns, and how long the longest waited if any timed out.
