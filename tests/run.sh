#!/bin/sh
# Feeds commands to the shell and checks what comes out. Run with: make test
SHELL_BIN="$(pwd)/shell"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP" || exit 1
fail=0

check() { # name, commands, text expected in the output
    out="$(printf '%b\nexit\n' "$2" | "$SHELL_BIN" 2>&1)"
    case "$out" in
        *"$3"*) echo "ok   $1" ;;
        *) echo "FAIL $1"; echo "$out"; fail=1 ;;
    esac
}

check "runs a command"       'echo hello'                              'hello'
check "pipe"                 'echo hello | tr a-z A-Z'                 'HELLO'
check "output redirection"   'echo saved > out.txt\ncat out.txt'       'saved'
check "input redirection"    'echo fromfile > in.txt\ncat < in.txt'    'fromfile'
check "both redirections"    'echo banana > a.txt\ntr a-z A-Z < a.txt > b.txt\ncat b.txt' 'BANANA'
check "cd changes directory" 'cd /\npwd'                               'noor-shell:/>'
check "bad cd reports error" 'cd /no/such/dir'                         'cd failed'
check "unknown command"      'definitely-not-a-command'                'noor-shell'
check "background job"       'sleep 0 &'                               'Background PID'
exit $fail
