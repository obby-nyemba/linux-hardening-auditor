# Linux Hardening Auditor

A Bash security checker for Linux. It reports weak settings, suggests fixes and shows what changed since the last run. The audit does not change your system settings; it only saves its own history file.

## Quick start

```bash
git clone https://github.com/obby-nyemba/linux-hardening-auditor.git
cd linux-hardening-auditor
sudo ./audit.sh
```

It runs without `sudo`, but SSH, password, sudo rule and some firewall checks are then skipped.

## Requirements

- Bash 4.4 or newer and standard Linux tools. On Alpine: `apk add bash`.
- Package manager: pacman, apt, dnf or apk.
- Optional: `pacman-contrib` (Arch updates), `arch-audit` (Arch vulnerabilities), `iproute2` (ports), `nmap` (network scan), `libnotify` (notifications).

## Commands

| Command | What it does |
|---|---|
| `sudo ./audit.sh` | Full local audit |
| `sudo ./audit.sh --network` | Also scans other devices on your network |
| `./audit.sh --explain TOPIC` | Plain-English help |
| `sudo ./install.sh 18:00` | Daily audit at 18:00 (systemd) |

Topics: ssh, firewall, ports, updates, permissions, accounts, kernel, services, encryption, suid, keys, docker, home.

Only use `--network` on networks you own or have permission to test.

## What it checks

- SSH settings, firewall and listening ports
- Pending updates, and known vulnerabilities on Arch
- File permissions, SSH private keys and home folders
- Accounts, sudo rules and the docker group
- Kernel settings, old plain-text services and disk encryption
- SUID files that no package owns

## Reading the results

| Label | Meaning |
|---|---|
| PASS | Looks fine |
| WARN | Worth reviewing |
| FAIL | Fix soon |
| SKIP | Could not or did not need to check; not scored |
| ACCEPTED | On your accept list; not scored |

The report ends with up to three problems to fix first. A good score does not prove the system is secure.

## Accept list

Add the ID shown beside a warning, then your reason:

```
no-encrypted-volume-detected   # test machine
```

- With `sudo`: `/etc/hardening-auditor/accept.conf` (owned by root, not writable by others)
- Without: `~/.config/hardening-auditor/accept.conf`

## Changes since last run

`NEW` is a problem that was not there last time. `GONE` means it was fixed, accepted or not checked. History is kept separately for normal, `sudo` and `--network` runs:

- `sudo`: `/var/lib/hardening-auditor/`
- Normal: `~/.local/state/hardening-auditor/`

## Scheduling and notifications

```bash
sudo ./install.sh 07:30                                   # set or change the time
systemctl list-timers hardening-audit.timer               # next run
sudo systemctl start hardening-audit.service              # run now
sudo journalctl -u hardening-audit.service -o cat         # read reports
```

The installer copies the code to `/usr/local/lib/hardening-auditor`. Run it again after updating. Missed runs happen after the next start-up. You are notified about new problems (on the first run, failures) while logged in. Window managers such as Hyprland need a notification daemon (`mako` or `dunst`).

To uninstall:

```bash
sudo systemctl disable --now hardening-audit.timer
sudo rm /etc/systemd/system/hardening-audit.{service,timer}
sudo rm -r /usr/local/lib/hardening-auditor
sudo systemctl daemon-reload
```

History and accept files are left in place.

## Project layout

```
audit.sh        entry point
install.sh      sets up the daily timer
notify.sh       runs the audit and sends notifications
lib/            detection, output, history, explanations
checks/         the checks
```

## Adding a check

1. Create `checks/name.sh` with a function `check_name`.
2. Report with `section`, `pass`, `warn "message" "fix" id`, `fail` (same arguments) or `skip`. Give a fixed `id` if the message contains numbers that change.
3. Call `check_name` in `audit.sh`, and add an `--explain` topic in `lib/explain.sh`.
4. Keep checks read-only and SKIP when a tool is missing.

## Testing status

Run so far only on a test machine with apt and without systemd, SSH or a firewall. The pacman, dnf and apk paths, `arch-audit`, SSH checks, network scan, installer and notifications still need testing.

See [CONTRIBUTING.md](CONTRIBUTING.md). Licensed under MIT, see [LICENSE](LICENSE).
