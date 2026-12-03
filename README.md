# Linux and Command Line Mastery

Hands-on practice with the Linux command line, covering file management, navigation, system monitoring, users and permissions, networking, pipes and redirection, and Bash scripting. Every exercise was run on a real Linux system (Ubuntu 24.04.5 LTS, kernel 6.18). The exact commands and their output are saved in `artifacts/sessions/`, and the screenshots were made from those transcripts.

The command line is how you work with cloud servers, containers and CI/CD pipelines, so this project focuses on building the habits and muscle memory that DevOps work depends on.

## Repository structure

```
linux-command-line-mastery/
├── README.md                  ← you are here
├── docs/
│   └── notes.md               ← command outputs, observations, troubleshooting
├── scripts/
│   ├── setup_workspace.sh     ← Task 6: directory creation + logging (variables, conditionals, loops)
│   ├── system_report.sh       ← health report: uptime, memory, disk (with % warning), top processes
│   ├── log_analyzer.sh        ← pipe-chain summary of a web access log
│   ├── run_exercises.sh       ← runs every exercise and records transcripts
│   └── render_screenshots.py  ← turns transcripts into terminal-style PNGs
├── screenshots/               ← 15 terminal screenshots, grouped by task
└── artifacts/
    ├── sessions/              ← full command + output transcript for each task
    ├── access.log             ← 200-line sample web log used for pipe exercises
    ├── setup.log              ← log written by setup_workspace.sh (two runs)
    ├── system_report.txt      ← output of system_report.sh
    └── *_extract.txt          ← config extracts (/etc/os-release, /etc/resolv.conf, /etc/passwd)
```

## Quick start

```bash
git clone https://github.com/<your-username>/linux-command-line-mastery.git
cd linux-command-line-mastery
chmod +x scripts/*.sh

./scripts/setup_workspace.sh myproject /tmp/projects   # build a project skeleton + log
./scripts/system_report.sh report.txt                  # health report, saved to file
./scripts/log_analyzer.sh artifacts/access.log         # summarise the sample log
sudo ./scripts/run_exercises.sh                        # re-run every exercise (needs root for useradd/chown)
```

## Command reference

| Area | Commands used | What they do |
|---|---|---|
| Create / copy / move | `touch`, `cp`, `mv`, `mkdir -p` | Make empty files, copy, move or rename, and create nested folders |
| Delete | `rm`, `rm -i`, `rm -r` | Remove files; `-i` asks first; `-r` removes folders recursively |
| View | `cat`, `less`, `head -n`, `tail -n` | Print a whole file, page through it, or show the first or last lines |
| Search | `find`, `grep -n/-w/-c/-ri` | Find files by name or type; search text with line numbers, whole words, counts, recursively |
| Navigate | `pwd`, `cd`, `cd ..`, `cd ~`, `cd -` | Show where you are; move by absolute or relative path, home, or previous directory |
| Explore | `ls -l/-lh/-ld/-R` | List with details, human-readable sizes, the directory itself, or recursively |
| Processes | `ps aux`, `ps -eo … --sort`, `top -b`, `pgrep`, `kill` | Snapshot or live view of processes; find a process by name and stop it |
| Resources | `uptime`, `free -m`, `df -hT` | Load averages, memory in MB, disk usage by filesystem |
| Users | `id`, `whoami`, `groupadd`, `useradd -m -G`, `getent` | Inspect identity; create groups and users; look up account databases |
| Permissions | `chmod 600/750`, `chmod u+x,g+rx,o-rwx`, `chown user:group`, `stat`, `sudo -u` | Numeric and symbolic modes, ownership, and testing access as another user |
| Networking | `hostname -I`, `/proc/net/route`, `/proc/net/tcp`, `/etc/resolv.conf`, `getent hosts`, `curl` | IP address, gateway, listening ports, DNS and connectivity. Fallbacks were needed because `ip`, `ss` and `ping` aren't installed (see notes) |
| Redirection | `>`, `>>`, `2>`, `2>&1`, `tee` | Overwrite, append, capture errors, merge streams, write to screen and file |
| Pipes | `\|` with `awk`, `sort`, `uniq -c`, `sort -rn`, `cut`, `wc -l` | Build one-liners that filter, count and rank data |
| Scripting | variables, arrays, `if`/`[[ ]]`, `for`, `while read`, functions, `exit` codes, `set -euo pipefail` | Reusable, safe automation |

## Completion checklist

- [x] **Task 1 – File management:** created, copied, renamed, moved and deleted files (including `rm -i` and `rm -r`); viewed files with `cat`, `less`, `head` and `tail`; searched with `find` and `grep`
- [x] **Task 2 – Directory navigation:** used absolute and relative paths, `..`, `~` and `-`; built a nested tree with `mkdir -p` and brace expansion; explored `/etc`, `/var/log` and `/tmp` (sticky bit)
- [x] **Task 3 – System monitoring:** ran `uptime`, `free -m`, `df -hT`, `ps aux`, custom `ps` columns and `top` in batch mode; started a background process and killed it
- [x] **Task 3 – Administration:** created a `devops` group and a `learner` user; used `chmod` (numeric and symbolic), `chown` and `stat`; showed an allowed and a denied read with `sudo -u`
- [x] **Task 4 – Networking:** found the IP, gateway, DNS servers and listening ports; tested HTTP connectivity; diagnosed a DNS failure from curl's exit code
- [x] **Task 5 – Pipes and redirection:** used `>`, `>>`, `2>` and `2>&1`; built pipe chains that rank IPs, count status codes and total process memory
- [x] **Task 6 – Shell scripting:** `setup_workspace.sh` uses variables, an array, conditionals, a loop, functions and logging; it's executable and validates its input with distinct exit codes
- [x] **Documentation:** this README and `docs/notes.md`
- [x] **Evidence:** 15 screenshots and 7 full session transcripts
- [x] **Artifacts:** sample log, script log, system report and config extracts

## Screenshots

| Task | Screenshots |
|---|---|
| 1. File management | [1](screenshots/01-file-management-1.png) · [2](screenshots/01-file-management-2.png) · [3](screenshots/01-file-management-3.png) |
| 2. Directory navigation | [1](screenshots/02-directory-navigation-1.png) · [2](screenshots/02-directory-navigation-2.png) |
| 3. System monitoring | [1](screenshots/03-system-monitoring-1.png) · [2](screenshots/03-system-monitoring-2.png) |
| 3. Users and permissions | [1](screenshots/03b-users-permissions.png) |
| 4. Networking | [1](screenshots/04-networking.png) |
| 5. Pipes and redirection | [1](screenshots/05-pipes-redirection-1.png) · [2](screenshots/05-pipes-redirection-2.png) |
| 6. Shell scripting | [1](screenshots/06-shell-scripting-1.png) · [2](screenshots/06-shell-scripting-2.png) · [3](screenshots/06-shell-scripting-3.png) · [4](screenshots/06-shell-scripting-4.png) |

![Users and permissions](screenshots/03b-users-permissions.png)

## Learning summary

**Small tools, combined, beat big tools.** The most useful single idea from this project is the pipe. `awk '{print $1}' access.log | sort | uniq -c | sort -rn | head` answers "who is hitting my server most?" in one line, and swapping the field number answers a different question. Each tool does one job, and the pipe joins them together.

**Streams matter.** Keeping stdout and stderr separate (`> ok.txt 2> err.txt`) shows why scripts send error messages to `>&2`. A caller can capture real output without errors mixed in, and `2>&1` merges the two streams only when you actually want that.

**Permissions are about who, not just what.** Reading the same file as its owner (allowed) and as `nobody` (`Permission denied`) made the owner/group/others model concrete. Numeric modes (`600`, `750`) are quicker to type, and symbolic modes (`u+x,o-rwx`) are safer when you only want to change one bit.

**Real systems rarely match the tutorial.** `ip`, `ss`, `netstat`, `ping` and `column` weren't installed, and package installs were blocked. I worked around this by reading `/proc/net/route` and `/proc/net/tcp` directly (the same files those tools read) and by using `curl` for connectivity tests. Knowing where tools get their data matters more than memorising flags.

**Scripts should be safe and repeatable.** `set -euo pipefail`, input validation with distinct exit codes, and a "skip if already done" check mean `setup_workspace.sh` can run twice without harm. Testing that second run caught a real bug: `logs/` was reported as newly created on every run. It's described in the notes.

**Watch out for self-matching.** `pkill -f 'sleep 300'` killed the shell running it, because the shell's own command line contained that text. Using `kill $!` (the PID of the last background job) is precise and avoids this.

Next steps: cron scheduling, `systemd` services, `journalctl`, `ssh` key management, and moving these scripts into a CI pipeline with `shellcheck` linting.
