# CTF Linux Fundamentals – Operation NightWatch

**Module:** Cybersecurity Training | **Level:** Beginner → Intermediate | **Environment:** Linux (SSH)
**Duration:** 3 to 4 hours | **Flags:** 17 | **Total:** 3050 points

## Scenario

You are a junior SOC analyst at **Atlas Corp**. A Linux server was breached last night. Your manager gives you SSH access to a copy of the machine and 17 missions to investigate, repair and secure it. Each mission hides one flag in the format `FLAG{...}`.

## How to connect

### Option A – run it on your own machine (recommended)

You need Docker installed and running (Docker Desktop on Windows/macOS, Docker Engine on Linux).

1. In the challenge folder, start your private copy:

   ```bash
   ./run_local.sh
   ```

2. Connect (the container is reachable from your machine only):

   ```bash
   ssh ctf@127.0.0.1 -p 2222
   ```

   Password: `student` (unless your instructor told you otherwise).

3. Start the missions:

   ```
   cd ~/CTF_Linux
   cat README.txt
   ```

If you stop the container, the next start rebuilds the challenges and your progress is lost. Use `docker pause ctf_local` / `docker unpause ctf_local` to take a break without losing progress, or `docker rm -f ctf_local && ./run_local.sh` to start over.

### Option B – connect to the instructor's machine

Your instructor gives you a line like:

```
ssh ctf@<IP> -p <PORT>
```

Enter your password, then start with:

```
cd ~/CTF_Linux
cat README.txt
```

## Rules

- Use the commands from the course: `whoami, hostname, uname, id, date, pwd, ls, cd, mkdir, touch, cp, mv, rm, cat, less, head, tail, grep, wc, chmod, chown, sudo, uptime, free, df, du, ps, top, ip, ping, ss, curl` and the operators `>` and `>>`.
- Do not delete challenge files you did not create. Do not scan or attack other machines.
- Submit flags exactly as found, including `FLAG{` and `}`.
- Hints are available from the instructor: **Hint 1 = −10 %**, **Hint 2 = −25 %** of the challenge points.

---

## LEVEL 1 – EASY (350 pts)

### C1 – Ghost in the Home (50 pts) · Parts 1–2
A file containing a flag is hidden inside `~/CTF_Linux`. A normal `ls` does not show it.
**Goal:** find the hidden file and read it.

### C2 – Needle in the Archive (100 pts) · Parts 2 and 4
The folder `Archive/` contains reports organised by **year** and by **phase** (Recon, Scanning, Exploitation): 27 files in total. Only one of them contains a flag.
**Goal:** locate the right file without opening the 27 files one by one.

### C3 – Workspace Builder (150 pts) · Part 3
Your manager wants a clean penetration-testing workspace. Inside `~/CTF_Linux`, build this:

1. A directory `Workspace` with 5 subdirectories: `Recon`, `Scanning`, `Exploitation`, `Reports`, `Backup`.
2. In `Recon`, a file `targets.txt` containing exactly **2 lines**: `192.168.1.10` and `192.168.1.20`. Write the lines with `>` then `>>`.
3. A **copy** of `targets.txt` in `Reports`.
4. In `Scanning`, create a file named `draft.txt`, then **rename** it to `nmap_scan.txt`.
5. A copy of `Reports/targets.txt` named `targets.bak` in `Backup`.

**Goal:** when everything is ready, the audit team's checker gives you the flag. Run: `sudo /opt/audit/verify_workspace.sh`

### C13 – Know Your System (50 pts) · Part 1
Before anything else, a SOC analyst must identify the machine. The audit team's checker wants three facts about this server.
**Goal:** find your **username**, the machine's **hostname** and the **kernel release** (just the version number, e.g. `6.1.0-xx-amd64`), then run:

```
sudo /opt/audit/verify_identity.sh <username> <hostname> <kernel_release>
```

---

## LEVEL 2 – MEDIUM (1600 pts)

### C4 – Brute-force Count (150 pts) · Part 4
The file `Logs/auth.log` contains 12 SSH authentication events. Someone is attacking the `root` account.
**Goal:** count the failed login attempts against `root`. The flag is `FLAG{root_N}` where `N` is that number.

### C5 – Locked Vault (150 pts) · Part 5
In `Vault/`, the file `flag.txt` is unreadable: even you, its owner, cannot open it. A script `unlock.sh` is also there.
**Goal:** make the flag readable using only permission commands, then read it.

### C6 – Sudo Privilege (200 pts) · Part 5
The audit team left a file `/opt/audit/classified.txt` that only `root` can read. The administrator gave you a **very limited** sudo permission.
**Goal:** find out which sudo command you are allowed to run, and use it to read the file. You must not become root.

### C7 – Ownership (200 pts) · Part 5
The file `/opt/audit/owner_test.txt` belongs to `root` with permissions `600`. Your sudo rights also allow you to change its owner.
**Goal:** become the owner of the file (to yourself, `ctf`), then read it as a normal user.

### C8 – Suspicious Process (150 pts) · Part 6
Something strange is running on the server. Its name looks like a flag.
**Goal:** list the running processes and find it. The flag is its name.

### C14 – Failed Login Report (150 pts) · Part 4
Your manager wants the failed logins from `Logs/auth.log` saved for the incident report. Inside `~/CTF_Linux`:

1. Create a directory `Results`.
2. Save **every line containing `Failed`** from `Logs/auth.log` into `Results/failed.log` (use `>`).
3. Save **only the number** of failed attempts into `Results/count.txt` (use `>`).

**Goal:** when the report is ready, run `sudo /opt/audit/verify_failed.sh` to get the flag.

### C15 – Confidential Files (200 pts) · Part 5
The company wants public and confidential documents separated and protected. Inside `~/CTF_Linux`, build:

```
Company/
|-- Public/information.txt          -> permissions 644
|-- Confidential/passwords.txt      -> permissions 600
`-- backup.sh                       -> permissions 755 (executable script)
```

**Goal:** create the structure, set the permissions with `chmod`, check them with `ls -l`, then run `sudo /opt/audit/verify_company.sh` to get the flag.

### C16 – Network Identity (200 pts) · Part 7
Users report network problems. Before diagnosing, document how this machine appears on the network.
**Goal:** find the machine's **IP address** and its **default gateway**, then run:

```
sudo /opt/audit/verify_network.sh <ip_address> <default_gateway>
```

### C17 – CPU Hog (200 pts) · Part 6
The server is slow. A process owned by `root` is eating CPU in the background.
**Goal:** identify the process consuming the most CPU, note its **PID**, then run `sudo /opt/audit/verify_cpu.sh <pid>` to get the flag. You must not kill it: it is evidence.

---

## LEVEL 3 – HARD (1100 pts)

### C9 – Disk Hog (200 pts) · Part 6
The `Storage/` directory contains five project folders: `alpha`, `bravo`, `charlie`, `delta`, `echo`. The server is running out of disk space and you must find the folder using the **most** space.
**Goal:** the flag is `FLAG{biggest_<name>}` where `<name>` is the folder name.

### C10 – Health Report (250 pts) · Parts 4 and 6
Before deploying the new application, you must produce a server health report. Create the directory `~/CTF_Linux/Report` and the file `health.txt` containing, **in this order**:

1. the hostname,
2. the system uptime,
3. the memory usage in human-readable format,
4. the disk space in human-readable format.

Build the file with `>` for the first command and `>>` for the next ones.
**Goal:** when the report is ready, run `sudo /opt/audit/verify_report.sh` to get the flag.

### C11 – Hidden Service (300 pts) · Part 7
The server runs a small web service that is **not** reachable from outside. It listens on a non-standard port, and the developer left information in the HTTP response.
**Goal:** discover the service, query it, follow the clue, and retrieve the flag.

### C12 – Incident Response (350 pts) · Part 4 (final boss)
`Logs/ssh_incident.log` contains 26 SSH events with source IP addresses. One IP address ran a brute-force attack against `root`; another one made a few attempts but gave up. The attacker finally **got in**.
**Goal:** identify the attacker (the IP with the most failed attempts against `root`) and the exact time of their **successful** root login. The flag format is:

```
FLAG{<attacker_ip>_<HH:MM:SS>}
```

---

## Scoreboard (to fill in)

| Challenge | Points | Hint 1 | Hint 2 | Score |
|---|---|---|---|---|
| C1 Ghost in the Home | 50 | | | |
| C2 Needle in the Archive | 100 | | | |
| C3 Workspace Builder | 150 | | | |
| C4 Brute-force Count | 150 | | | |
| C5 Locked Vault | 150 | | | |
| C6 Sudo Privilege | 200 | | | |
| C7 Ownership | 200 | | | |
| C8 Suspicious Process | 150 | | | |
| C9 Disk Hog | 200 | | | |
| C10 Health Report | 250 | | | |
| C11 Hidden Service | 300 | | | |
| C12 Incident Response | 350 | | | |
| C13 Know Your System | 50 | | | |
| C14 Failed Login Report | 150 | | | |
| C15 Confidential Files | 200 | | | |
| C16 Network Identity | 200 | | | |
| C17 CPU Hog | 200 | | | |
| **Total** | **3050** | | | |
