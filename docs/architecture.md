# Architecture and troubleshooting

The physical Git root selects a queue under ~/.bboy/loop. Run loop init to
print its path. Each sequential task ID has NUL-delimited program and check
arguments. Bash arrays preserve boundaries without shell parsing. An explicit
shell interpreter can still execute scripts. Only approve trusted programs.
Keep HOME and PATH private and stable. Review pending work when replacing
a checkout at an existing path. Approval records HEAD at approval or retry time. A different commit at dispatch returns the task to pending without spending a retry. Dirty files, interpreter versions and environment can still change.

A directory lock serializes writers. A runner walks one ordered snapshot.
Atomic renames publish state. Pending becomes ready on approval. Before
launch, running consumes an attempt. Completion records done or failed.
Status reports state and attempt count. UTC history records task ID, event
and number (attempt for transitions, exit status for run/check).
Start returns 1 for failed attempts, 2 for usage or lock errors, 0 for
success or no runnable work. Codes 124 and 130 denote deadline and stop
when accompanied by an exit event with the actual wait status.
Missing executables return 127. Clone setup failures return 125.

The supervisor polls process groups every 100 ms. Deadlines have one-second
resolution. Each stage limits per-process CPU seconds to the task timeout,
disables core dumps and limits individual file size with ulimit -f 65536.
These are cooperative safeguards. Detached processes, absolute paths,
external services and shared credentials are outside isolation. Do not run
daemons. Clones consume space and omit uncommitted files. Use foreground
programs in disposable accounts for unfamiliar work.

## Recovery

After a signal or crash, inspect loop status and the task's pid and workspace
files. Check for live children and partial writes. Once the previous runner
and every child have stopped, use `loop recover --confirm`. Recovery rejects
live recorded groups, archives a stale lock and marks running tasks interrupted.
It never guesses whether an external effect completed. If a crash preceded
the lock PID write, independently verify no owner exists and move the
incomplete lock aside before recovery. There is no exactly-once guarantee
for external effects. Inspect the task before explicitly retrying it.

The [Smallest Agent](https://github.com/obra/smallest-agent) experiment
prompted a design question about what belongs outside a model loop.
Here approval, scheduling and verification are original Shell code.

## Checkout selection

Run from the checkout or one of its subdirectories. If a Git hook or wrapper
exports GIT_DIR, GIT_WORK_TREE, GIT_COMMON_DIR or GIT_INDEX_FILE, the command
stops with exit 2. Run it from a fresh terminal in the intended checkout.
The root must contain no control characters. This keeps a trailing newline
from selecting a similarly named sibling directory. Spaces are supported.

## Revision changes during an attempt

With `--check`, the worker checks HEAD before launching either stage. The
supervisor compares HEAD again after each successful stage, in the actual
task directory. A changed or missing commit at that point records
`invalidated 1`, blocks any remaining check and fails the attempt. History
keeps the child exit code. A mismatch caught at worker startup returns 125.
Inspect partial effects before retrying. A retry repeats the whole program.

Programs intended to commit or switch revisions can run without a check.
Approve a separate verification task on the resulting revision. These checks
compare commit IDs at stage boundaries. They do not cover uncommitted edits
or temporary changes reversed within a stage.
