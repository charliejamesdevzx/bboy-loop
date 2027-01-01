# Engineering ledger

## 0.1.0

Tested ten cases on Apple Silicon including a killed supervisor, duplicate
runner rejection, retry exhaustion, isolated copies and literal arguments.
Review identified the orphan window after a hard kill. Recovery now checks
recorded process groups and requires confirmation. Bash 3.2 empty arrays
need guarded expansion. Hosted results are tracked in Actions.

### Pre-release review

A regression fixture showed an approved program could run after switching revisions. Record HEAD at approval and retry, then compare at dispatch and in the worker. A stale approval consumes no attempt.
