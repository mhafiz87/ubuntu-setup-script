#!/usr/bin/env bash
# Self-check for apply_setup_block, the trickiest logic in setup.sh (marker
# replace on the user's real ~/.bashrc). Run: tests/selftest.sh
# FAILED and ONLY are read by setup.sh's run_step.
# shellcheck disable=SC2034
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
# shellcheck source=../setup.sh
. ./setup.sh

pass=0
fail=0
check() {
    if eval "$2"; then
        pass=$((pass + 1))
        echo "ok - $1"
    else
        fail=$((fail + 1))
        echo "FAIL - $1"
    fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
block="$tmp/block"
printf '# >>> ubuntu-setup >>>\nexport A=1\n# <<< ubuntu-setup <<<\n' > "$block"

# 1. Appends to a file without markers, user lines kept.
f="$tmp/a"
printf 'user line\n' > "$f"
apply_setup_block "$f" "$block"
check "append keeps user line" "grep -q 'user line' '$f'"
check "append adds block" "grep -q 'export A=1' '$f'"

# 2. Replaces an existing block; outside lines kept, old block content gone.
f="$tmp/b"
printf 'top\n# >>> ubuntu-setup >>>\nexport OLD=1\n# <<< ubuntu-setup <<<\nbottom\n' > "$f"
apply_setup_block "$f" "$block"
check "replace drops old content" "! grep -q 'OLD=1' '$f'"
check "replace keeps head" "grep -q '^top$' '$f'"
check "replace keeps tail" "grep -q '^bottom$' '$f'"
check "exactly one marker pair" "[ \$(grep -c 'ubuntu-setup >>>' '$f') -eq 1 ]"

# 3. Idempotent rerun.
cp "$f" "$tmp/b1"
apply_setup_block "$f" "$block"
check "rerun is idempotent" "cmp -s '$f' '$tmp/b1'"

# 4. Symlink is materialized; the old target is never written through.
orig="$tmp/orig"
link="$tmp/link"
printf 'orig content\n' > "$orig"
ln -s "$orig" "$link"
apply_setup_block "$link" "$block"
check "symlink replaced by real file" "[ ! -L '$link' ]"
check "symlink target untouched" "grep -q 'orig content' '$orig' && ! grep -q 'A=1' '$orig'"

# 5. Broken block (start without end) falls back to appending a fresh one.
f="$tmp/c"
printf 'keep me\n%s\nhalfway\n' '# >>> ubuntu-setup >>>' > "$f"
apply_setup_block "$f" "$block"
check "broken block still gets a valid block" "[ \$(grep -c 'ubuntu-setup >>>' '$f') -eq 2 ] && grep -q 'export A=1' '$f'"

# 6. run_step records a failing step's short name and keeps going.
fake_flag="$tmp/fake.flag"
fake_ok() { return 0; }
fake_fail() { : > "$fake_flag"; return 1; }
FAILED=()
ONLY=""
run_step fake_ok
run_step fake_fail
check "run_step records failure" "[ \"\${FAILED[*]}\" = 'fake-fail' ]"
check "run_step continued after failure" "[ -e '$fake_flag' ]"

# 7. --only skips unlisted steps entirely (the failing fake must not run).
FAILED=()
rm "$fake_flag"
ONLY="fake-ok"
run_step fake_fail
check "--only skips unlisted step" "[ ! -e '$fake_flag' ] && [ \${#FAILED[@]} -eq 0 ]"
ONLY=""

echo "$((pass + fail)) checks: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
