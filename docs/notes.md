# Project Notes – Linux and Command Line Mastery

Detailed log of each exercise: the key commands, what the output showed, and the problems I hit along the way. Full, unedited command and output transcripts are in [`../artifacts/sessions/`](../artifacts/sessions/).

**Environment**

| Item | Value |
|---|---|
| OS | Ubuntu 24.04.5 LTS (noble) |
| Kernel | 6.18 x86_64 |
| Shell | GNU Bash |
| Working dir | `/tmp/cli-lab` (scratch area, recreated by every run) |
| User | `root`, so `sudo -u <user>` was used to test access as other users |
| Date | 3 December 2026 |

---

## Task 1 – File management

Transcript: `artifacts/sessions/01-file-management.txt` · Screenshots: `01-file-management-*.png`

| Command | Observation |
|---|---|
| `touch notes.txt report.txt todo.txt && ls -l` | Three files, each 0 bytes. The default mode is `-rw-r--r--` (644) because umask is `022` |
| `echo '…' > notes.txt && cat notes.txt` | `>` wrote one line, and `cat` printed it back |
| `cp notes.txt notes_backup.txt` | The copy appeared, and the original is unchanged |
| `mv todo.txt tasks.txt` | In the same folder, `mv` renames the file |
| `mkdir old && mv report.txt old/ && ls -R` | Into a folder, `mv` moves the file; `ls -R` shows `./old: report.txt` |
| `echo y \| rm -i tasks.txt` | `rm -i` asked `remove regular empty file 'tasks.txt'?`, and the piped `y` answered it |
| `rm -r old` | Removed the folder and its contents. There's no recycle bin, so this can't be undone |
| `head -n 3` / `tail -n 2 sample.txt` | Printed lines 1–3 and lines 49–50 of a 50-line file made with `seq` |
| `less -FX sample.txt` | `less` is an interactive pager. `-F` quits if the text fits on one screen and `-X` leaves the output visible, which lets it run inside a script |
| `find /etc -maxdepth 1 -name '*.conf' -type f` | Found the `.conf` files directly under `/etc` (`adduser.conf`, `ca-certificates.conf` …) |
| `grep -nw 'line 4' sample.txt` | One match, `4:line 4 of the sample file` |
| `grep -c 'sample' sample.txt` | `50`, one per line |
| `grep -ri 'ubuntu' /etc/os-release` | Case-insensitive match on 9 lines |

**Troubleshooting:** my first `grep -n 'line 4'` returned 11 matches (line 4 and lines 40–49), because grep matches substrings. Adding `-w` restricts it to whole words, so `line 40` no longer matches.

---

## Task 2 – Directory navigation

Transcript: `02-directory-navigation.txt`

| Command | Observation |
|---|---|
| `pwd` | `/tmp/cli-lab` |
| `mkdir -p projects/app/{src,tests,docs}` | Brace expansion plus `-p` built 5 folders in one command, with no error if they already exist |
| `cd projects/app/src && pwd` | Relative path, resolved from the current folder: `/tmp/cli-lab/projects/app/src` |
| `cd /tmp/cli-lab/projects/app/docs` | Absolute path (starts with `/`), which works from anywhere |
| `cd ../../..` | Went up three levels, back to `/tmp/cli-lab` |
| `cd ~` then `cd -` | `~` is `/root` (root's home folder), and `cd -` jumps back to the previous directory |
| `ls /etc \| wc -l` | **166** entries. `/etc` holds system-wide configuration |
| `ls -lh /var/log` | Variable data: logs (`apt/`, `journal/`, `btmp`, `faillog`). `/var` grows over time |
| `ls -ld /tmp` | `drwxrwxrwt`. The trailing `t` is the **sticky bit**: anyone can create files, but only a file's owner can delete it |

**Standard directories (quick reference)**

| Path | Purpose |
|---|---|
| `/etc` | System configuration (text files) |
| `/var` | Variable data: logs, caches, mail, spool |
| `/tmp` | Temporary files, often cleared on reboot |
| `/home`, `/root` | Home folders for users and for root |
| `/usr/bin`, `/usr/sbin` | User and admin programs |
| `/proc` | Virtual filesystem that exposes kernel and process information as files |

---

## Task 3 – System monitoring and administration

Transcripts: `03-system-monitoring.txt`, `03b-users-permissions.txt`

### Monitoring

| Command | Result | Meaning |
|---|---|---|
| `uptime` | `load average: 0.00, 0.00, 0.00` | 1, 5 and 15-minute averages of runnable tasks. 0.00 means idle |
| `free -m` | total 8023 MB, used ~390 MB, available ~7630 MB, swap 0 | Plenty of memory. `available` (not `free`) is the number to watch, because it counts reclaimable cache |
| `df -hT -x tmpfs -x devtmpfs -x fuse.rclone` | `/` 29% used. `/opt/claude-code` is **94%** used | `-x` hides virtual and network mounts. The 94% mount is the one `system_report.sh` flags |
| `ps aux \| head` | PID 1 is the init process | `aux` = all users, user-oriented format, including processes with no terminal |
| `ps -eo pid,user,%cpu,%mem,comm --sort=-%mem` | Custom columns, biggest memory user first | Much easier to read than full `ps aux` lines |
| `top -b -n 1` | 73 tasks, 95% idle CPU | `-b` (batch) and `-n 1` make `top` print once, so it can be scripted |
| `sleep 300 &` → `pgrep -a sleep` → `kill $!` | The process started, was found by name, and got SIGTERM. `pgrep` then found nothing | `$!` is the PID of the last background job |

**Troubleshooting: `pkill -f` killed its own shell.** My first attempt was `bash -c "sleep 300 & …; pkill -f 'sleep 300' && echo killed"`. `killed` never printed. `pkill -f` matches the *full command line*, and the `bash -c` process's own command line contained the text `sleep 300`, so it killed itself too. Fix: `kill $!` targets one exact PID. Lesson: be careful with `pkill -f` and `pgrep -f` patterns.

**Troubleshooting: duplicate `df` rows.** `df -h / /tmp /var` printed the same `/dev/vda` line three times, because all three paths live on the same filesystem. Listing by filesystem type (`-x` excludes) gives one row per filesystem.

### Users, groups and permissions

| Command | Result |
|---|---|
| `groupadd -f devops && useradd -m -s /bin/bash -G devops learner` | User `learner` created with a home folder and bash shell, and added to `devops` |
| `id learner` | `uid=30033(learner) … groups=30033(learner),30002(devops)` |
| `getent group devops` | `devops:x:30002:learner` |
| `chmod 600 secret.conf` | `-rw-------`: only the owner can read or write |
| `chown learner:devops secret.conf` | The owner and group changed (needs root) |
| `chmod u+x,g+rx,o-rwx deploy.sh` | Symbolic mode → `-rwxr-x---` (750) |
| `stat -c '%A %a %U:%G %n'` | Shows the symbolic and numeric modes side by side: `-rw------- 600 learner:devops` |
| `sudo -u learner cat secret.conf` | ✅ Read OK, because learner is the owner |
| `sudo -u nobody cat secret.conf` | ❌ `Permission denied`, because "others" have no bits set |

**Permission digits:** r = 4, w = 2, x = 1, added up for each of owner/group/others. `750` = rwx (7) for the owner, r-x (5) for the group and --- (0) for others.

**sudo note:** these exercises ran as root, so `sudo` was used to *drop* to another user (`sudo -u`) rather than to gain privileges. On a normal account, `sudo <cmd>` runs the command as root once your user is in the `sudo` group. `sudo -l` lists what you're allowed to run.

---

## Task 4 – Networking basics

Transcript: `04-networking.txt`

**Problem:** `command -v ip ss netstat ping` returned nothing, because none of them are installed in this minimal image. `apt install iproute2 iputils-ping net-tools` wasn't possible because package downloads are blocked in this environment. So I went to the data those tools read.

| Goal | Usual command | Fallback used | Result |
|---|---|---|---|
| IP address | `ip addr` | `hostname -I` | `192.0.2.2` |
| Routing table / gateway | `ip route` | `/proc/net/route` decoded with `awk` | default via `eth0`, gateway **192.0.2.1** |
| DNS servers | `resolvectl status` | `/etc/resolv.conf` | `8.8.8.8`, `8.8.4.4` |
| Name lookup | `nslookup` / `dig` | `getent hosts localhost` | `127.0.0.1 localhost` (from `/etc/hosts`) |
| Listening ports | `ss -tln` / `netstat -tln` | `/proc/net/tcp`, state `0A` = LISTEN, port hex → decimal | 4 listening TCP ports, including 2024 |
| Connectivity | `ping` | `curl -w '%{http_code} %{time_total}'` | `HTTP 200 in ~0.23s` to api.github.com |

**Decoding `/proc/net/route`:** the gateway `010200C0` is little-endian hex. Read it byte by byte backwards: `C0.00.02.01` → `192.0.2.1`. The awk one-liner does this with `substr`.

**Troubleshooting a DNS failure:** `curl https://pypi.org` failed with `curl: (6) Could not resolve host`, and `echo $?` printed `6`. curl exit code **6 = DNS resolution failed**, which is a different problem from 7 (couldn't connect) or 28 (timeout). The sandbox only allows certain hosts, which explains it. On a real server the next checks would be `/etc/resolv.conf`, `dig pypi.org` and the firewall or proxy.

On a full system, the standard commands would be:

```bash
ip addr show          # interfaces and IPs
ip route              # routing table, default gateway
ss -tulpn             # listening TCP/UDP ports with process names
ping -c 4 8.8.8.8     # ICMP reachability (4 packets)
```

---

## Task 5 – Pipes and redirection

Transcript: `05-pipes-redirection.txt` · Sample data: `artifacts/access.log` (200 generated web requests)

| Command | Result | Lesson |
|---|---|---|
| `echo first > out.txt; echo second >> out.txt` | Two lines | `>` truncates the file, `>>` appends |
| `ls /does-not-exist 2> errors.txt; echo $?` | exit code `2`, error saved in the file | `2>` redirects stderr only |
| `ls /etc/hostname /nope > ok.txt 2> err.txt` | Good output in `ok.txt`, error in `err.txt` | The two streams are independent |
| `… > all.txt 2>&1` | Both in one file | Order matters: `2>&1` must come *after* `> file` |
| `grep ' 404 ' access.log \| wc -l` | **19** | Spaces around 404 avoid matching byte counts like `1404` |
| `awk '{print $1}' … \| sort \| uniq -c \| sort -rn \| head -3` | `74 10.0.0.5`, `37 203.0.113.9`, `30 192.168.1.20` | `uniq` only merges *adjacent* duplicates, so `sort` must come first |
| `awk '{print $9}' … \| sort \| uniq -c \| sort -rn` | 200 → 139, 404 → 19, 403 → 15, 500 → 14, 301 → 13 | 48 of 200 requests (24%) were errors |
| `ps aux \| awk 'NR>1 {sum+=$6} END {…}'` | total RSS ≈ 308 MB | `awk` can do arithmetic across lines; `NR>1` skips the header |
| `cut -d: -f1,7 /etc/passwd \| grep bash \| sort` | Accounts with a bash login shell, including the new `learner` | `cut` splits on a delimiter |

`scripts/log_analyzer.sh` packages these pipe chains into a reusable report.

---

## Task 6 – Shell scripting

Transcript: `06-shell-scripting.txt` · Script: `scripts/setup_workspace.sh` · Log: `artifacts/setup.log`

**Concepts used**

| Concept | Where in `setup_workspace.sh` |
|---|---|
| Variables and defaults | `BASE_DIR="${2:-$HOME/projects}"` |
| Array | `SUBDIRS=(src docs tests logs config backups)` |
| Conditionals | `[[ -z … ]]` (missing argument), regex check `=~`, `[[ -f … ]]` (already done) |
| Loop | `for dir in "${SUBDIRS[@]}"` |
| Functions | `usage()` and `log()` (prints to the screen and appends to the log with `>>`) |
| Exit codes | `0` success, `1` missing argument, `2` invalid name; errors go to stderr with `>&2` |
| Safety | `set -euo pipefail` |
| Permissions | `chmod 750 config/` |

**Test runs**

| Run | Result |
|---|---|
| `ls -l setup_workspace.sh` before `chmod +x` | `-rw-r--r--`, not executable |
| After `chmod +x *.sh` | `-rwxr-xr-x` |
| No arguments | `Error: no project name given.` plus usage → exit **1** |
| `'bad name!'` | `Error: 'bad name!' contains invalid characters.` → exit **2** |
| `webapp /tmp/cli-lab/projects` (1st run) | 6 folders + README created, `config/` set to 750 → exit 0 |
| Same command (2nd run) | `0 created, 6 skipped`, so the script is idempotent (safe to re-run) |

**Bug found and fixed:** in the first version, the second run said `[OK] created logs/` even though `logs/` already existed. The script creates `logs/` *before* the loop (so it can log from the start), and I had excluded `logs` from the "already exists" check to avoid a false SKIP on the first run. The fix was to check for the `.gitkeep` marker the script leaves in each folder it sets up: `[[ -f "$target/.gitkeep" ]]`. Now both runs report correctly.

**Other scripts**

- `system_report.sh` — uptime, memory, disk and top processes. A `while read` loop over `df -P` output prints `WARNING: /opt/claude-code is 94% full` when usage reaches 80% or more. With a filename argument it saves the report via `tee` (see `artifacts/system_report.txt`).
- `log_analyzer.sh` — top IPs, status codes, top paths and the error count for any access log.
- `run_exercises.sh` — re-runs every exercise and rewrites `artifacts/sessions/`.

**Other gotchas**

- `column` wasn't installed, so `column -t` failed with `command not found`. I replaced it with `awk printf` and fixed-width fields (`%-10s`).
- Interactive tools (`top`, `less`) hang inside scripts. Use `top -b -n 1` and `less -FX`, or plain `cat`/`head`.
- Long `ps aux` lines wrap badly. `cut -c1-110` or `ps -eo <columns>` keeps them readable.

---

## Reproducing the results

```bash
sudo ./scripts/run_exercises.sh                                       # regenerates artifacts/sessions/*.txt
python3 scripts/render_screenshots.py artifacts/sessions screenshots  # regenerates screenshots/*.png
```

Timestamps, PIDs, memory figures and port numbers will differ on another machine.
