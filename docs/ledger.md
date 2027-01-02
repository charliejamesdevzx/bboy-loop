# Engineering ledger

## 0.1.0

Tested ten cases on Apple Silicon including a killed supervisor, duplicate
runner rejection, retry exhaustion, isolated copies and literal arguments.
Review identified the orphan window after a hard kill. Recovery now checks
recorded process groups and requires confirmation. Bash 3.2 empty arrays
need guarded expansion. Hosted results are tracked in Actions.

### Pre-release review

A regression fixture showed an approved program could run after switching revisions. Record HEAD at approval and retry, then compare at dispatch and in the worker. A stale approval consumes no attempt.

## 0.1.1

Reproduced two checkout selection failures using a redirected Git environment
and a directory whose name ends in a newline. Preserve the complete Git path
before validation and reject overrides before state access. Tests also check
that a nested directory with spaces uses the parent checkout's state.

## 0.1.2

A fixture changed commits before the check and another changed commits inside
the check in a clone. Both previously reported success. Recheck the approved
revision at stage boundaries and keep the original result in history. A
program with no acceptance command can still deliberately create a commit.

## 0.2.0

An operator could pause the whole queue but could not hold a single ready
task. Revoke under the writer lock and persist pending before removing the
approval record. Tests check selective dispatch, inspection, reapproval,
invalid transitions and unchanged retry limits.

## 0.3.0

Added a lock-free JSON queue snapshot. Only validated fields enter the
report. Build and validate all rows before printing, so malformed records
cannot expose command data or leave partial JSON. Tests cover stale
approvals, held locks, empty and stopped queues and invalid state files.
