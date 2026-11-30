#!/usr/bin/env bash
# Self-check for apply_setup_block (marker replace on the user's real ~/.bashrc, the
# trickiest logic in setup.sh) and the gpg credential store guards.
# Run: tests/selftest.sh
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

# 8. configure_gpg_credential_store must never create personal state twice and never
#    attempt keygen when it cannot prompt. gpg/pass/git-credential-manager are shadowed
#    by recording shims so nothing real is touched, and HOME points into $tmp.
shim_log="$tmp/shim.calls"
store_fpr=1111222233334444AAAABBBBCCCCDDDDEEEEFFFF
mkdir -p "$tmp/bin"
cat >"$tmp/bin/gpg" <<'SHIM'
#!/usr/bin/env bash
printf '%s\n' "gpg $*" >>"${SHIM_LOG:-/dev/null}"
printf 'sec:xxxxxxxx:22:1D:1234567890ABCDEF:20260101T000000:20270101T000000::scESC:::\n'
printf 'fpr:::::::::%s\n' "${STORE_FPR:?}"
SHIM
cat >"$tmp/bin/pass" <<'SHIM'
#!/usr/bin/env bash
printf '%s\n' "pass $*" >>"${SHIM_LOG:-/dev/null}"
[ "$1" = show ] && echo ok
exit 0
SHIM
cat >"$tmp/bin/git-credential-manager" <<'SHIM'
#!/usr/bin/env bash
printf '%s\n' "git-credential-manager $*" >>"${SHIM_LOG:-/dev/null}"
SHIM
chmod +x "$tmp/bin/gpg" "$tmp/bin/pass" "$tmp/bin/git-credential-manager"

old_home=$HOME
old_path=$PATH
old_has_tty=$(declare -f has_tty)
has_tty() { return 0; }
export PATH="$tmp/bin:$PATH" SHIM_LOG="$shim_log" STORE_FPR="$store_fpr"

# 8a. Secret key present, no pass store: keygen skipped, store created, then probed.
: >"$shim_log"
HOME="$tmp/home-a" configure_gpg_credential_store </dev/null >"$tmp/a.out" 2>&1
check "existing key skips keygen" "! grep -q 'quick-generate-key' '$shim_log'"
check "missing store gets pass init" "grep -q 'pass init $store_fpr' '$shim_log'"
check "store gets write-probed" "grep -q 'pass insert' '$shim_log'"
check "probe entry is removed" "grep -q 'pass rm' '$shim_log'"
check "diagnose needs an explicit yes" "! grep -q 'diagnose' '$shim_log'"

# 8b. Pass store already initialized: the id is never replaced.
mkdir -p "$tmp/home-b/.password-store"
printf '%s\n' "$store_fpr" >"$tmp/home-b/.password-store/.gpg-id"
: >"$shim_log"
HOME="$tmp/home-b" configure_gpg_credential_store </dev/null >"$tmp/b.out" 2>&1
check "existing store is not re-inited" "! grep -q 'pass init' '$shim_log'"
check "existing store still verified" "grep -q 'pass show' '$shim_log'"

# 8c. --yes: only prints the manual steps.
ASSUME_YES=1
: >"$shim_log"
HOME="$tmp/home-c" configure_gpg_credential_store </dev/null >"$tmp/c.out" 2>&1
ASSUME_YES=0
check "--yes prints the manual steps" "grep -q 'pass init <fingerprint>' '$tmp/c.out'"
check "--yes touches nothing" "[ ! -s '$shim_log' ]"

# 8d. The predicates the guards are built from.
check "fpr parser takes the first fpr after sec" \
    "[ \"\$(printf 'sec::\nfpr:::::::::AAAA\nfpr:::::::::BBBB\n' | first_fpr_of_sec)\" = 'AAAA' ]"
check "valid_gpg_uid accepts name + email" "valid_gpg_uid 'Jane' 'jane@example.com'"
check "valid_gpg_uid rejects a hostless email" "! valid_gpg_uid 'Jane' 'jane@example'"
check "valid_gpg_uid rejects an empty name" "! valid_gpg_uid '' 'jane@example.com'"

# Restore what section 8 borrowed.
HOME=$old_home
PATH=$old_path
eval "$old_has_tty"

echo "$((pass + fail)) checks: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
