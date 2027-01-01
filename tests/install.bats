@test "install upgrade remove and preserve unrelated executable" {
  export PREFIX="$BATS_TEST_TMPDIR/my prefix"
  script="$BATS_TEST_DIRNAME/../scripts/install.sh"
  "$script"
  "$script"
  "$PREFIX/bin/loop" help
  "$script" uninstall
  [ ! -e "$PREFIX/bin/loop" ]
  echo mine >"$PREFIX/bin/loop"
  run "$script"
  [ "$status" = 1 ]
  grep mine "$PREFIX/bin/loop"
}
