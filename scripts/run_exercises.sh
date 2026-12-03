#!/usr/bin/env bash
#
# run_exercises.sh — run every project exercise and record each command with its output.
#
# Each task writes a transcript to artifacts/sessions/<task>.txt so the results
# can be reviewed later (and turned into screenshots).
#
# Usage (from the repo root):
#   ./scripts/run_exercises.sh
#
set -uo pipefail     # no -e: some commands are *meant* to fail (error-redirection demos)

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SESS_DIR="$REPO_DIR/artifacts/sessions"
LAB="/tmp/cli-lab"
mkdir -p "$SESS_DIR"

# run "<command>" — print it like a prompt, then run it and show stdout+stderr.
run() {
    echo "lab\$ $1"
    bash -c "$1" 2>&1
    echo
}

# section <file> — send everything that follows to a transcript file (and the screen).
section() {
    CURRENT="$SESS_DIR/$1.txt"
    : > "$CURRENT"
}

rm -rf "$LAB" && mkdir -p "$LAB" && cd "$LAB" || exit 1

# ---------------------------------------------------------------- 1. File management
section 01-file-management
{
run "touch notes.txt report.txt todo.txt && ls -l"
run "echo 'Linux is the universal interface for cloud systems.' > notes.txt && cat notes.txt"
run "cp notes.txt notes_backup.txt && ls"
run "mv todo.txt tasks.txt && ls"
run "mkdir old && mv report.txt old/ && ls -R"
run "rm notes_backup.txt && ls"
run "echo y | rm -i tasks.txt; echo; ls   # rm -i asks before deleting (answered y)"
run "rm -r old && ls"
run "seq -f 'line %g of the sample file' 1 50 > sample.txt && head -n 3 sample.txt && tail -n 2 sample.txt"
run "less -FX sample.txt | head -n 5   # less is interactive; -F/-X let it print and exit here"
run "find /etc -maxdepth 1 -name '*.conf' -type f | sort | head -n 5"
run "grep -nw 'line 4' sample.txt   # -w: whole word, so 'line 40' does not match"
run "grep -c 'sample' sample.txt   # -c counts matching lines"
run "grep -ri 'ubuntu' /etc/os-release"
} | tee -a "$CURRENT"

# ---------------------------------------------------------------- 2. Directory navigation
section 02-directory-navigation
{
run "pwd"
run "mkdir -p projects/app/{src,tests,docs} && find projects | sort"
run "cd projects/app/src && pwd                # relative path"
run "cd /tmp/cli-lab/projects/app/docs && pwd  # absolute path"
run "cd projects/app/src && cd ../../.. && pwd # .. goes up one level"
run "cd ~ && pwd && cd - >/dev/null && pwd      # ~ is home, - is the previous dir"
run "ls /etc | head -n 8 && echo ... && ls /etc | wc -l"
run "ls -lh /var/log | head -n 6"
run "ls -ld /tmp   # note the 't' sticky bit: anyone can write, only owners can delete"
} | tee -a "$CURRENT"

# ---------------------------------------------------------------- 3. System monitoring & admin
section 03-system-monitoring
{
run "uptime"
run "free -m"
run "df -hT -x tmpfs -x devtmpfs -x efivarfs -x fuse.rclone   # -T shows type, -x hides virtual/network mounts"
run "ps aux | head -n 6 | cut -c1-110   # cut trims long command lines"
run "ps -eo pid,user,%cpu,%mem,comm --sort=-%mem | head -n 6   # custom columns, sorted by memory"
run "top -b -n 1 | head -n 12   # -b = batch mode so top prints once and exits"
run "sleep 300 & echo \"started PID \$!\"; pgrep -a sleep; kill \$! && echo \"sent SIGTERM to \$!\"; sleep 0.2; pgrep -a sleep || echo 'no sleep processes left'"
} | tee -a "$CURRENT"

section 03b-users-permissions
{
run "id && whoami"
run "groupadd -f devops && useradd -m -s /bin/bash -G devops learner 2>/dev/null; id learner"
run "getent group devops"
run "echo 'db_password=changeme' > secret.conf && ls -l secret.conf"
run "chmod 600 secret.conf && ls -l secret.conf   # owner read/write only"
run "chown learner:devops secret.conf && ls -l secret.conf"
run "touch deploy.sh && chmod u+x,g+rx,o-rwx deploy.sh && ls -l deploy.sh   # symbolic mode"
run "stat -c '%A %a %U:%G %n' secret.conf deploy.sh"
run "sudo -u learner cat secret.conf && echo 'learner can read (owner)'"
run "sudo -u nobody cat secret.conf   # expected to fail: 'others' have no access"
run "chmod 755 /tmp/cli-lab && sudo -u learner whoami"
} | tee -a "$CURRENT"

# ---------------------------------------------------------------- 4. Networking
# hex2dec: portable hex -> decimal for awk (gawk does not convert "0x.." strings, mawk does)
HEXFN='function h(x,  i,n){n=0; for(i=1;i<=length(x);i++) n=n*16+index("0123456789ABCDEF",toupper(substr(x,i,1)))-1; return n}'
section 04-networking
{
run "for t in ip ss ping netstat; do printf '%-8s %s\n' \$t \"\$(command -v \$t || echo 'not installed')\"; done"
run "hostname && hostname -I"
run "ip -br addr 2>/dev/null || echo 'ip not available'   # brief view of interfaces and IPs"
run "ip route 2>/dev/null || echo 'ip not available'      # routing table and default gateway"
run "awk '$HEXFN NR>1 && \$2==\"00000000\" {g=\$3; printf \"%s default gateway: %d.%d.%d.%d\\n\", \$1, h(substr(g,7,2)), h(substr(g,5,2)), h(substr(g,3,2)), h(substr(g,1,2)); exit}' /proc/net/route   # same answer, decoded from /proc"
run "grep -v '^#' /etc/resolv.conf | grep -v '^\$'"
run "getent hosts localhost github.com"
run "ss -tln 2>/dev/null || echo 'ss not available'   # listening TCP sockets"
run "awk '$HEXFN NR>1 && \$4==\"0A\" {split(\$2,a,\":\"); print \"LISTEN tcp port\", h(a[2])}' /proc/net/tcp | sort -u   # same, from /proc/net/tcp"
run "timeout 8 ping -c 3 -W 2 8.8.8.8; echo \"ping exit code: \$?\"   # 0 = replies, 1 = no replies, 124 = timed out"
run "curl -sS -o /dev/null -w 'HTTP %{http_code} in %{time_total}s\\n' https://api.github.com   # application-level (HTTPS) test"
run "curl -sS -o /dev/null https://no-such-host.invalid; echo \"curl exit code: \$?\"   # 6 = DNS failure (7 refused, 28 timeout)"
} | tee -a "$CURRENT"

# ---------------------------------------------------------------- 5. Pipes & redirection
section 05-pipes-redirection
{
# build a realistic sample web log for the pipe exercises
python3 - <<'PY' > access.log
import random
random.seed(7)
ips = ["10.0.0.5","10.0.0.8","192.168.1.20","172.16.4.2","10.0.0.5","203.0.113.9"]
paths = ["/","/login","/api/users","/api/orders","/static/app.js","/admin"]
codes = [200]*12 + [301,404,404,500,403]
for i in range(200):
    print(f'{random.choice(ips)} - - [03/Dec/2026:10:{i//60:02d}:{i%60:02d} +0000] "GET {random.choice(paths)} HTTP/1.1" {random.choice(codes)} {random.randint(200,5000)}')
PY
run "head -n 3 access.log && wc -l access.log"
run "echo 'first line' > out.txt && echo 'second line' >> out.txt && cat out.txt   # > overwrites, >> appends"
run "ls /does-not-exist 2> errors.txt; echo \"exit code: \$?\"; cat errors.txt"
run "ls /etc/hostname /nope > ok.txt 2> err.txt; echo '--ok--'; cat ok.txt; echo '--err--'; cat err.txt"
run "ls /etc/hostname /nope > all.txt 2>&1; cat all.txt   # 2>&1 merges errors into stdout"
run "grep ' 404 ' access.log | wc -l"
run "awk '{print \$1}' access.log | sort | uniq -c | sort -rn | head -n 3   # top client IPs"
run "awk '{print \$9}' access.log | sort | uniq -c | sort -rn             # requests per status"
run "ps aux | awk 'NR>1 {sum+=\$6} END {printf \"total RSS: %.1f MB\\n\", sum/1024}'"
run "cat /etc/passwd | cut -d: -f1,7 | grep bash | sort"
} | tee -a "$CURRENT"
cp access.log "$REPO_DIR/artifacts/access.log"

# ---------------------------------------------------------------- 6. Shell scripting
section 06-shell-scripting
{
cp "$REPO_DIR/scripts/"*.sh "$LAB/" && chmod -x "$LAB/"*.sh   # start non-executable to show chmod +x
run "ls -l setup_workspace.sh"
run "chmod +x *.sh && ls -l setup_workspace.sh"
run "./setup_workspace.sh; echo \"exit code: \$?\""
run "./setup_workspace.sh 'bad name!'; echo \"exit code: \$?\""
run "./setup_workspace.sh webapp /tmp/cli-lab/projects"
run "./setup_workspace.sh webapp /tmp/cli-lab/projects   # second run: existing folders are skipped"
run "find projects/webapp -maxdepth 1 | sort && ls -ld projects/webapp/config"
run "cat projects/webapp/logs/setup.log"
run "./log_analyzer.sh access.log"
} | tee -a "$CURRENT"
cp "$LAB/projects/webapp/logs/setup.log" "$REPO_DIR/artifacts/setup.log"

# ---------------------------------------------------------------- extra artifacts
"$REPO_DIR/scripts/system_report.sh" "$REPO_DIR/artifacts/system_report.txt" > /dev/null
cp /etc/os-release "$REPO_DIR/artifacts/os-release_extract.txt"
grep -v '^#' /etc/resolv.conf > "$REPO_DIR/artifacts/resolv_conf_extract.txt"
cut -d: -f1,3,6,7 /etc/passwd > "$REPO_DIR/artifacts/passwd_users_extract.txt"

echo "Transcripts written to $SESS_DIR"
