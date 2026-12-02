# CTF Linux – Teacher Guide (CONFIDENTIAL)

## 1. Deployment

### Recommended: students run it locally (no access to your machine)

On your machine, export a portable image:

```bash
./make_image_bundle.sh           # produces ctf-linux-image.tar.gz
```

Give each student `run_local.sh`, `ctf-linux-image.tar.gz` and `STUDENT_GUIDE.md`.
The student runs `./run_local.sh` and connects to `ssh ctf@127.0.0.1 -p 2222`.
Nothing is exposed on your machine or the network.

### Alternative: instructor-hosted containers (classroom LAN)

```bash
cd ctf-docker
sudo ./run_ctf.sh 2 2201        # 2 students, ports 2201..2202, 2 GB RAM each
cat credentials.txt              # one SSH line + password per student
```

If you already ran the previous version, remove the old containers first:
`docker rm -f $(docker ps -aq --filter name=ctf_)` then run `run_ctf.sh` again.

Reset one student: `docker restart ctf_1` (all flags and files are rebuilt).
Remove everything after class: `docker rm -f $(docker ps -aq --filter name=ctf_)`.

## 2. Flags and solutions

| # | Challenge | Level | Pts | Flag |
|---|---|---|---|---|
| C1 | Ghost in the Home | Easy | 50 | `FLAG{hidden_files_are_not_invisible}` |
| C2 | Needle in the Archive | Easy | 100 | `FLAG{ls_R_and_grep_are_my_friends}` |
| C3 | Workspace Builder | Easy | 150 | `FLAG{workspace_built_like_a_pro}` |
| C4 | Brute-force Count | Medium | 150 | `FLAG{root_7}` |
| C5 | Locked Vault | Medium | 150 | `FLAG{permissions_decide_who_gets_in}` |
| C6 | Sudo Privilege | Medium | 200 | `FLAG{sudo_is_power_use_it_wisely}` |
| C7 | Ownership | Medium | 200 | `FLAG{chown_gives_you_ownership}` |
| C8 | Suspicious Process | Medium | 150 | `FLAG{ps_aux_spotted_me}` |
| C9 | Disk Hog | Hard | 200 | `FLAG{biggest_charlie}` |
| C10 | Health Report | Hard | 250 | `FLAG{health_report_ready_for_deploy}` |
| C11 | Hidden Service | Hard | 300 | `FLAG{ss_and_curl_found_the_hidden_service}` |
| C12 | Incident Response | Hard | 350 | `FLAG{185.220.101.7_09:47:55}` |
| C13 | Know Your System | Easy | 50 | `FLAG{know_your_system_first}` |
| C14 | Failed Login Report | Medium | 150 | `FLAG{failed_logins_extracted}` |
| C15 | Confidential Files | Medium | 200 | `FLAG{least_privilege_applied}` |
| C16 | Network Identity | Medium | 200 | `FLAG{network_identity_confirmed}` |
| C17 | CPU Hog | Medium | 200 | `FLAG{top_caught_the_cpu_hog}` |

Total: 3050 points (Easy 350, Medium 1600, Hard 1100).

## 3. Solutions and hints

Hint 1 costs 10 % of the challenge points, Hint 2 costs 25 %.

### C1 – Ghost in the Home
- **Hint 1:** Some files start with a dot.
- **Hint 2:** Look at the option `-a` of `ls`.
- **Solution:**
```bash
cd ~/CTF_Linux
ls -la
cat .secret_flag.txt
```

### C2 – Needle in the Archive
- **Hint 1:** `ls` has an option to list subdirectories recursively.
- **Hint 2:** `grep` can search a whole directory with `-r`.
- **Solution:**
```bash
ls -R Archive
grep -r "FLAG" Archive      # -> Archive/2024/Exploitation/report_2.txt
```

### C3 – Workspace Builder
- **Hint 1:** Create the 5 folders first, then the files one by one.
- **Hint 2:** `>` overwrites, `>>` appends. `mv` can rename a file.
- **Solution:**
```bash
cd ~/CTF_Linux
mkdir Workspace
cd Workspace
mkdir Recon Scanning Exploitation Reports Backup
echo "192.168.1.10" > Recon/targets.txt
echo "192.168.1.20" >> Recon/targets.txt
cp Recon/targets.txt Reports/
touch Scanning/draft.txt
mv Scanning/draft.txt Scanning/nmap_scan.txt
cp Reports/targets.txt Backup/targets.bak
sudo /opt/audit/verify_workspace.sh
```
The checker prints which condition fails, so students can fix it themselves.

### C4 – Brute-force Count
- **Hint 1:** `grep` can count matches with `-c`.
- **Hint 2:** You need lines that contain both `Failed` and `root`.
- **Solution:**
```bash
grep -c "Failed password for root" Logs/auth.log     # 7
```

### C5 – Locked Vault
- **Hint 1:** Run `ls -l Vault` and read the permission column of `flag.txt`.
- **Hint 2:** Two valid ways: `chmod` the flag file, or make `unlock.sh` executable and run it.
- **Solution (path A):**
```bash
ls -l Vault
chmod 400 Vault/flag.txt
cat Vault/flag.txt
```
**Solution (path B):**
```bash
chmod +x Vault/unlock.sh
./Vault/unlock.sh
cat Vault/flag.txt
```

### C6 – Sudo Privilege
- **Hint 1:** `sudo -l` lists what you are allowed to run.
- **Hint 2:** The allowed command is very specific: copy it exactly.
- **Solution:**
```bash
sudo -l
sudo cat /opt/audit/classified.txt
```

### C7 – Ownership
- **Hint 1:** `ls -l /opt/audit` shows the owner and permissions.
- **Hint 2:** `sudo -l` shows the exact `chown` command allowed.
- **Solution:**
```bash
ls -l /opt/audit
sudo chown ctf /opt/audit/owner_test.txt
cat /opt/audit/owner_test.txt
```

### C8 – Suspicious Process
- **Hint 1:** `ps aux` lists all processes with their command line.
- **Hint 2:** Filter the output with `grep`.
- **Solution:**
```bash
ps aux | grep FLAG
```
The flag is in the COMMAND column. (The `grep` line itself also appears: ignore it.)

### C9 – Disk Hog
- **Hint 1:** `du -sh` gives the size of a directory in human-readable format.
- **Hint 2:** Use `du -sh` on each folder (or `*`) inside `Storage/`.
- **Solution:**
```bash
cd ~/CTF_Linux/Storage
du -sh *
# alpha 1.1M | bravo 2.1M | charlie 6.1M | delta 3.1M | echo 4.1M
```
`charlie` is the biggest → `FLAG{biggest_charlie}`.

### C10 – Health Report
- **Hint 1:** Four commands: `hostname`, `uptime`, `free -h`, `df -h`.
- **Hint 2:** The first one uses `>`, the three others use `>>`. Create the `Report` folder first.
- **Solution:**
```bash
cd ~/CTF_Linux
mkdir Report
hostname > Report/health.txt
uptime  >> Report/health.txt
free -h >> Report/health.txt
df -h   >> Report/health.txt
sudo /opt/audit/verify_report.sh
```

### C11 – Hidden Service
- **Hint 1:** `ss -tuln` shows listening ports. One of them is not SSH.
- **Hint 2:** `curl -I` shows only the HTTP headers: read them carefully.
- **Solution:**
```bash
ss -tuln                                   # 127.0.0.1:31337
curl -I http://127.0.0.1:31337             # header: X-Hint: Look at /status-9c2e
curl http://127.0.0.1:31337/status-9c2e    # flag
```

### C12 – Incident Response
- **Hint 1:** First isolate the lines with `Failed` and `root`, then count per IP with `grep -c`.
- **Hint 2:** After finding the attacker, search `Accepted` lines that also match `root`.
- **Solution:**
```bash
cd ~/CTF_Linux/Logs
grep "Failed password for root" ssh_incident.log          # two IPs appear
grep -c "Failed password for root from 185.220.101.7" ssh_incident.log   # 9
grep -c "Failed password for root from 45.33.32.156"  ssh_incident.log   # 4
grep "Accepted" ssh_incident.log | grep "root"           # 09:47:55
```
Attacker: `185.220.101.7`, successful login at `09:47:55` → `FLAG{185.220.101.7_09:47:55}`.

### C13 – Know Your System (course Part 1)
- **Hint 1:** Three separate commands: `whoami`, `hostname`, `uname`.
- **Hint 2:** `uname -r` prints only the kernel release.
- **Solution:**
```bash
whoami                      # ctf
hostname                    # ctf-N
uname -r                    # e.g. 6.1.0-xx-amd64 (depends on the host)
sudo /opt/audit/verify_identity.sh ctf "$(hostname)" "$(uname -r)"
```
Note: the hostname and kernel differ per container/host, so the checker compares against the live values.

### C14 – Failed Login Report (course Part 4, Exercise 4)
- **Hint 1:** `grep "Failed" file > newfile` saves the matching lines.
- **Hint 2:** `grep -c` prints the count; redirect it into `count.txt`. Create `Results` first.
- **Solution:**
```bash
cd ~/CTF_Linux
mkdir Results
grep "Failed" Logs/auth.log > Results/failed.log
grep -c "Failed" Logs/auth.log > Results/count.txt      # 9
sudo /opt/audit/verify_failed.sh
```
The checker compares against a root-only reference copy of the log, so editing `Logs/auth.log` does not help.

### C15 – Confidential Files (course Part 5, Exercise 5)
- **Hint 1:** `mkdir -p` creates parent directories; `touch` creates empty files.
- **Hint 2:** 644 = `rw-r--r--`, 600 = `rw-------`, 755 = `rwxr-xr-x`. Verify with `ls -l`.
- **Solution:**
```bash
cd ~/CTF_Linux
mkdir -p Company/Public Company/Confidential
touch Company/Public/information.txt Company/Confidential/passwords.txt Company/backup.sh
chmod 644 Company/Public/information.txt
chmod 600 Company/Confidential/passwords.txt
chmod 755 Company/backup.sh
ls -l Company/Public Company/Confidential Company
sudo /opt/audit/verify_company.sh
```

### C16 – Network Identity (course Part 7, Exercise 7)
- **Hint 1:** `ip addr` or `hostname -I` gives the IP address.
- **Hint 2:** `ip route` – the gateway is on the line starting with `default via`.
- **Solution:**
```bash
hostname -I                 # e.g. 172.17.0.2
ip route                    # default via 172.17.0.1 dev eth0 ...
sudo /opt/audit/verify_network.sh 172.17.0.2 172.17.0.1    # use the real values
```
Values depend on the Docker network, so each student must read their own.

### C17 – CPU Hog (course Part 6, Exercise 6)
- **Hint 1:** `top` sorts by CPU by default (quit with `q`); `ps aux` has a %CPU column.
- **Hint 2:** The process name contains `sync`. The PID is the first number on the line.
- **Solution:**
```bash
top                         # first line of the process list: backup_sync_worker, user root
ps aux | grep backup_sync   # PID is the second column
sudo /opt/audit/verify_cpu.sh <pid>
```
The process runs as root (students cannot kill it) and is niced to 19, so it does not slow the other tasks noticeably. The checker only accepts a root-owned process named `backup_sync_worker`, so a decoy started by the student does not count.

## 4. Notes

- **Shortcut on purpose:** `grep -r "FLAG" ~/CTF_Linux` finds C1 and C2 directly. This is acceptable because they are Easy, and it teaches `grep -r`. The other flags are not stored in readable files, so they must be earned.
- **Validators:** the C3, C10, C13, C14, C15, C16 and C17 checkers are root-only scripts (mode 700) run through exact `sudo` rules. Students cannot read them, so the flag cannot be read from the script. The C13, C16 and C17 rules accept arguments (`script *`); the scripts only compare strings and never execute them.
- **Sudo is strictly limited** to nine rules (two plain commands and seven checkers). Students have no root shell.
- **CPU:** the C17 process burns idle CPU inside each container (niced, limited by `--cpus 0.5`). With 20 containers the host sees up to ~10 cores of low-priority load; lower `N` or the container CPU limit if the host is small.
- **Disk:** each container writes about 16 MB for C9. 20 students ≈ 320 MB.
- **C8 process**, **C17 process** and **C11 web service** restart automatically when you run `docker restart ctf_N`.
- I could not run Docker in my environment: test the deployment once with `./run_ctf.sh 1` before class.

## 5. Course coverage

| Course part | Challenges |
|---|---|
| 1 Introduction | C1, C13 |
| 2 Navigation | C1, C2 |
| 3 File management | C3 |
| 4 Reading and searching | C2, C4, C10, C12, C14 |
| 5 Permissions | C5, C6, C7, C15 |
| 6 System administration | C8, C9, C10, C17 |
| 7 Networking | C11, C16 |
| 8 Final project | C12 (combines grep, wc/-c, filtering, analysis) |
