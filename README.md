# BBOY Loop

Run an approved list of local programs with a deadline, an optional second
check and a durable record of outcomes. Bash and Git suffice.
[Install and remove](docs/install.md).

In a Git checkout with a README.md, try a read-only task.

```sh
loop init
loop doctor
id=$(loop add --retries 1 --check test -s README.md -- git status --short)
loop inspect "$id"
loop approve "$id"
loop start --max 5 --timeout 60 --budget 180
loop status
loop history
```

The check runs only after a successful program. Without a check, exit zero
is the criterion. Child output is discarded. History records status codes.
Use `loop add --approve -- forge verify` to queue an immediate approval for
a static check in a Forge-initialized checkout. Neither tool requires the other.

## Control a run

* Start runs in the foreground. From a second terminal, `loop pause` drains
  active work and `loop stop` requests cancellation. Both persist.
  Use `loop resume` with any desired limits to clear the request and start.
* A failed or interrupted task needs `loop retry "$id"` before another
  start, subject to the retry allowance set at add time (0–9, default 0).
  Review partial effects first. A retry repeats the whole attempt.
* Default limits are 20 attempts, 300 seconds per attempt and 900 seconds
  overall. Positive whole numbers up to 99999 are accepted. Limits apply
  per invocation. Stopped or leftover tasks never start automatically.
* One worker uses the current checkout. `loop start --jobs 2` runs up to
  two jobs in separate local clones of committed HEAD (maximum four).
  Changes stay in the copies. Inspect the workspace file inside each task
  directory. No merges or deletions occur automatically.

Read [recovery and architecture](docs/architecture.md) and
[security](SECURITY.md) before scheduling programs that write data.

Approval requires a committed baseline. If HEAD changes before dispatch, the task returns to pending. Review the new checkout and use `loop inspect "$id"` before approving again. Uncommitted edits are outside this guard.

## Withdraw approval

Run `loop revoke "$id"` to put a ready task back into pending without
deleting its command or resetting its retry count. Other tasks remain ready.
Inspect the task and use `loop approve "$id"` when it should run again.

A runner owns the queue lock until it exits. If a run is in progress, use
`loop pause`, wait for active work to finish and check `loop status` before
revoking a remaining ready task. Revocation cannot interrupt a running task
or undo completed work.

## Read the queue from automation

`loop status --json` emits a schema 1 snapshot, including during a run.
It omits program arguments, paths and child output. It never approves,
retries or consumes work.

```sh
loop status --json
# Optional jq example to list tasks needing attention
loop status --json | jq -r '.tasks[] | select(.state == "failed" or .approval_current == false) | .id'
```

The control request is `none`, `pause` or `stop`. A lock can belong to an
active writer or be stale. Each task has an ID, state, attempt count, retry
limit and check flag. For ready tasks, `approval_current` compares the
approved commit to HEAD. For all other states it is null. A running queue
can change between reads. Dispatch always rechecks approval.
