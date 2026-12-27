---
name: queue-heavy-task
description: Run a heavy task in a queue shared with the other agents on the machine, first come, first served, with priority for what the user waits on, so that none is killed for memory. Use before running a test suite, a full build, a renderer or a commit whose hook runs them while other agents may be working on the same machine, when starting several agents that will, or when such a task was killed (SIGKILL, exit 137, a worker "terminated").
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
   waiting did nothing, left nothing to clear, and is simply run again. Name
   the task with `--name`, as the user's conventions name a background
   command, so that the queue's status says whose it is. The script ends as
   the command did, with its exit status. It needs `flock`; without it, run
   the command as it is and say so in your report.
3. **Take the priority queue only for what the user waits on now,** such as
   the checks of work about to go to them for review; the user's conventions
   say which. `queued.sh --priority <command>` runs ahead of every standard
   task and in turn with other priority tasks. A standard task that is
   running is stopped for it, and the script runs that task again from the
   start, still ahead of the standard tasks behind it, once the priority
   queue has been empty for a moment: its caller only waits longer, and
   reads in the output that the run above that line is void. A priority
   queue that every task takes is the standard one again.
4. **Queue only what can be stopped and run again.** Whatever goes through
   either queue may be stopped at any moment, by the queue or by a kill, and
   must give the same result run again from the start, with nothing left
   half-written: a check, a test suite, a build, a render, a commit. A step
   that is not safe to repeat, such as a rebase or a script that commits and
   then checks, stays outside the queue; only its heavy part goes in.
   Whatever the command leaves running when it ends is stopped with it.
5. **Pass a file where the command would read standard input,** such as a
   commit's message with `--file`. A queued command is given no standard
   input, which a second run could not read again.
6. **Keep each turn short,** since every other agent waits behind it and a long
   wait times out. Queue the parts of a long job one by one, such as the checks
   and then the build, so that others get a turn in between; batch quick ones,
   such as a set of renders, into a single turn instead of queueing each. Never
   queue a command that queues its own steps: it would wait behind itself
   forever.
7. **Read a kill as a kill:** a task that ends by SIGKILL or exit 137, or whose
   worker "exited unexpectedly", ran out of memory, even where that shows up as
   a failed test or a commit its hook refused. Run it again without debugging
   it.
8. **Cap how much the task runs at once,** such as its workers, jobs or threads,
   from the start. The queue holds off other heavy tasks, not the lighter ones
   every agent runs beside it, so a tool that starts a worker for every core can
   run out of memory in its own turn. Set the cap on the queued call, e.g.
   `VITEST_MAX_WORKERS=2 bash <this skill's directory>/queued.sh npm test`, with
   a number that fits the machine, and lower it if the task is killed again.

`queued.sh --status` lists what is running and what waits in each queue, by
name and for how long, without joining either. It is for whoever is asked how
the queue stands; a waiting task needs nothing of it and is told nothing
meanwhile.

When you start agents that will run anything heavy, point each to this skill in
its brief, or by message if it is already running, and name what is heavy in
this project and the cap that fits the machine: a queue or a cap only some use
protects no one. Give them all the same `HEAVY_QUEUE_DIR` if each has its own
`/tmp`. Tell the user that tasks took turns, and how long the longest waited if
any timed out.
