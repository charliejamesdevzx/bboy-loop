setup() {
  export HOME="$BATS_TEST_TMPDIR/home" L="$BATS_TEST_DIRNAME/../bin/loop"
  cd "$BATS_TEST_TMPDIR"
  mkdir home project
  cd project
  git init -q -b main
  git config user.name test
  git config user.email test@example.org
  echo initial >file
  git add file
  git commit -qm initial
  Q=$("$L" init)
}
@test "approval, literal arguments, verification and no duplicate execution" {
  id=$("$L" add --check test -f '$(touch bad)' -- touch '$(touch bad)')
  "$L" start
  [ ! -f '$(touch bad)' ]
  "$L" approve "$id"
  "$L" start
  [ -f '$(touch bad)' ]
  [ ! -e bad ]
  "$L" start
  "$L" status | grep 'done 1'
}
@test "failed check, output omission and retry limit" {
  id=$("$L" add --approve --retries 1 --check false -- echo secret)
  run "$L" start
  [ "$status" = 1 ]
  "$L" history | grep 'check 1'
  ! grep secret "$Q/history"
  "$L" retry "$id"
  run "$L" start
  [ "$status" = 1 ]
  run "$L" retry "$id"
  [ "$status" = 2 ]
}
@test "pause, resume and iteration cap" {
  "$L" add --approve -- touch a
  "$L" add --approve -- touch b
  "$L" pause
  "$L" start
  [ ! -f a ]
  "$L" resume --max 1
  [ -f a ] && [ ! -f b ]
  "$L" start
  [ -f b ]
}
@test "timeout kills process group" {
  "$L" add --approve -- sh -c 'sleep 3;touch late'
  run "$L" start --timeout 1
  [ "$status" = 1 ]
  "$L" history | grep 'run 124'
  sleep 3
  [ ! -f late ]
}
@test "parallel jobs work in separate copies" {
  for n in a b; do "$L" add --approve --check test -f "$n" -- touch "$n"; done
  "$L" start --jobs 2
  [ ! -f a ] && [ ! -f b ]
  [ "$("$L" status | grep -c done)" = 2 ]
}
@test "stale lock and interrupted checkpoint require explicit recovery" {
  id=$("$L" add --approve -- touch unsafe)
  mkdir "$Q/lock"
  echo 99999999 >"$Q/lock/pid"
  echo 'running 1' >"$Q/$id/state"
  run "$L" start
  [ "$status" = 2 ]
  "$L" recover --confirm
  "$L" start
  "$L" status | grep interrupted
  [ ! -e unsafe ]
}
@test "reject invalid budgets and recursion" {
  run "$L" start --max 0
  [ "$status" = 2 ]
  "$L" add --approve -- "$L" start
  run "$L" start
  [ "$status" = 1 ]
  "$L" history | grep 'run 2'
}
@test "real crash fences a still-running child and prevents replay" {
  id=$("$L" add --approve -- sh -c 'touch started; sleep 2')
  "$L" inspect "$id" | grep started
  "$L" start 3>&- >/dev/null 2>&1 &
  runner=$!
  for i in {1..100}; do
    [ ! -e started ] || break
    sleep 0.05
  done
  [ -e started ]
  run "$L" start
  [ "$status" = 2 ]
  kill -KILL "$runner"
  wait "$runner" || :
  run "$L" recover --confirm
  [ "$status" = 2 ]
  sleep 2.2
  "$L" recover --confirm
  "$L" status | grep 'interrupted 1'
}
@test "stop records cancellation and missing program returns 127" {
  "$L" add --approve -- sh -c 'touch started;sleep 10'
  "$L" start 3>&- >/dev/null 2>&1 &
  runner=$!
  for i in {1..100}; do
    [ ! -e started ] || break
    sleep 0.05
  done
  [ -e started ]
  "$L" stop
  wait "$runner" || :
  "$L" history | grep 'run 130'
  "$L" add --approve -- no-such-command-bboy
  run "$L" resume
  [ "$status" = 1 ]
  "$L" history | grep 'run 127'
}
@test "changed HEAD invalidates approval until inspected and approved again" {
  id=$("$L" add --approve -- touch ran)
  echo change >>file
  git commit -qam change
  run "$L" start
  [ "$status" = 1 ]
  [ ! -e ran ]
  "$L" status | grep "pending 0"
  "$L" history | grep "stale 0"
  "$L" approve "$id"
  "$L" start
  [ -e ran ]
}
@test "refuse inherited checkout overrides before writing state" {
  mkdir "$BATS_TEST_TMPDIR/elsewhere"
  cd "$BATS_TEST_TMPDIR/elsewhere"
  run env GIT_DIR="$BATS_TEST_TMPDIR/project/.git" GIT_WORK_TREE="$BATS_TEST_TMPDIR/project" "$L" init
  [ "$status" = 2 ]
  [[ "$output" == *GIT_DIR* ]]
}
@test "reject a root ending in newline instead of using its sibling" {
  odd="$BATS_TEST_TMPDIR/"$'project\n'
  mkdir "$odd"
  cd "$odd"
  git init -q -b main
  run "$L" init
  [ "$status" = 2 ]
  [[ "$output" == *path* ]]
}
@test "nested directories and spaces select the same checkout" {
  parent=$("$L" init)
  mkdir 'nested folder'
  cd 'nested folder'
  [ "$("$L" init)" = "$parent" ]
}
@test "a redirected runner cannot consume a different checkout's task" {
  "$L" add --approve -- touch unexpected
  original=$PWD
  cd "$BATS_TEST_TMPDIR"
  run env GIT_DIR="$original/.git" GIT_WORK_TREE="$original" "$L" start
  [ ! -e "$original/unexpected" ]
  [ "$status" = 2 ]
  cd "$original"
  "$L" status | grep 'ready 0'
}
@test "a program cannot dispatch an approved check against another commit" {
  echo next >>file
  git commit -qam next
  "$L" add --approve --check touch checked -- git checkout -q --detach HEAD^
  run "$L" start
  [ ! -e checked ]
  [ "$status" = 1 ]
  "$L" history | grep 'run 0'
  "$L" history | grep 'invalidated 1'
  "$L" status | grep 'failed 1'
}
@test "a check that moves HEAD cannot pass even in a parallel copy" {
  echo next >>file
  git commit -qam next
  before=$(git rev-parse HEAD)
  "$L" add --approve --check git checkout -q --detach HEAD^ -- true
  run "$L" start --jobs 2
  [ "$status" = 1 ]
  [ "$(git rev-parse HEAD)" = "$before" ]
  "$L" history | grep 'check 0'
  "$L" history | grep 'invalidated 1'
  "$L" status | grep 'failed 1'
}
@test "a task without a check may intentionally move HEAD" {
  echo next >>file
  git commit -qam next
  "$L" add --approve -- git checkout -q --detach HEAD^
  "$L" start
  "$L" status | grep 'done 1'
}
@test "revocation holds just one task until explicit approval" {
  id=$("$L" add --approve --check test -f held -- touch held)
  "$L" add --approve -- touch other
  "$L" revoke "$id"
  "$L" start
  [ ! -e held ]
  [ -e other ]
  "$L" status | grep -F "$id pending 0"
  "$L" history | grep -F "$id revoke 0"
  "$L" inspect "$id" | grep -F 'check test -f held'
  "$L" approve "$id"
  "$L" start
  [ -e held ]
  "$L" status | grep -F "$id done 1"
}
@test "revocation cannot refresh the retry budget" {
  id=$("$L" add --approve --retries 1 -- false)
  run "$L" start
  [ "$status" = 1 ]
  "$L" retry "$id"
  "$L" revoke "$id"
  "$L" status | grep -F "$id pending 1"
  "$L" approve "$id"
  run "$L" start
  [ "$status" = 1 ]
  run "$L" retry "$id"
  [ "$status" = 2 ]
  "$L" status | grep -F "$id failed 2"
}
@test "revocation rejects malformed IDs, pending and completed tasks" {
  id=$("$L" add -- true)
  for value in ../state "$id" t99999999; do
    run "$L" revoke "$value"
    [ "$status" = 2 ]
  done
  "$L" approve "$id"
  run "$L" revoke "$id" extra
  [ "$status" = 2 ]
  "$L" start
  run "$L" revoke "$id"
  [ "$status" = 2 ]
  "$L" status | grep -F "$id done 1"
}
@test "JSON status is readable while locked and never includes command arguments" {
  run "$L" status --json
  [ "$output" = '{"schema":1,"control":"none","locked":false,"tasks":[]}' ]
  id=$("$L" add --retries 2 --approve --check test -f private -- echo 'secret "value"')
  "$L" pause
  mkdir "$Q/lock"
  run "$L" status --json
  [ "$status" = 0 ]
  [ "$output" = '{"schema":1,"control":"pause","locked":true,"tasks":[{"id":"t00000001","state":"ready","attempts":0,"retry_limit":2,"has_check":true,"approval_current":true}]}' ]
  rmdir "$Q/lock"
  "$L" revoke "$id"
  "$L" status --json | grep -F '"approval_current":null'
}
@test "JSON status shows stale approvals without consuming tasks" {
  id=$("$L" add --approve -- touch unexpected)
  "$L" add -- echo private
  echo update >>file
  git commit -qam update
  before=$("$L" history)
  run "$L" status --json
  [ "$status" = 0 ]
  grep -F '"approval_current":false},{"id":"t00000002","state":"pending"' <<<"$output"
  [ "$before" = "$("$L" history)" ]
  "$L" status | grep -F "$id ready 0"
  [ ! -e unexpected ]
}
@test "JSON status reports failed attempts and persistent stops" {
  "$L" add --approve -- false
  run "$L" start
  [ "$status" = 1 ]
  "$L" stop
  "$L" status --json | grep -F '"control":"stop"' | grep -F '"state":"failed","attempts":1' | grep -F '"approval_current":null'
}
@test "JSON status rejects malformed queue records without leaking them" {
  "$L" add -- true
  id=$("$L" add -- true)
  printf 'ready 1\nsecret' >"$Q/$id/state"
  run "$L" status --json
  [ "$status" = 2 ]
  [ "$output" = "loop: invalid task state" ]
  run "$L" status --json extra
  [ "$status" = 2 ]
}
@test "JSON status rejects tab separators and impossible attempt counts" {
  id=$("$L" add -- true)
  for value in $'ready\t0' 'failed 10' 'done 01'; do
    printf '%s\n' "$value" >"$Q/$id/state"
    run "$L" status --json
    [ "$status" = 2 ]
    [ "$output" = 'loop: invalid task state' ]
  done
}
