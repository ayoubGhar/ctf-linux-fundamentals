#!/bin/bash
# Runs as root inside the container: builds the CTF, starts services, runs sshd.
set -e

CTF_PASS="${CTF_PASS:-student}"
echo "ctf:${CTF_PASS}" | chpasswd

BASE=/home/ctf/CTF_Linux
rm -rf "$BASE" /opt/audit
mkdir -p "$BASE" /opt/audit
cd "$BASE"

cat > /etc/motd << 'EOT'

  =====================================================
     CTF LINUX FUNDAMENTALS  -  Operation NightWatch
  =====================================================
  Start with:   cd ~/CTF_Linux && cat README.txt

EOT

cat > README.txt << 'EOT'
=== OPERATION NIGHTWATCH ===
Company : Atlas Corp          Your role : junior SOC / sysadmin analyst

A server was breached last night. Your manager gives you access to
this machine and 17 missions. Each mission hides one flag: FLAG{...}

Rules
 - Use the commands seen in the course (pwd, ls, cd, mkdir, touch, cp, mv,
   rm, cat, less, head, tail, grep, wc, chmod, chown, sudo, uptime, free,
   df, du, ps, top, ip, ping, ss, curl, > and >>).
 - Your workspace is ~/CTF_Linux. The audit team also left tools in /opt/audit.
 - Do not delete the challenge files. Do not attack other machines.
 - Submit flags to your instructor exactly as found.
EOT

# ---------- C1 : hidden file ----------
echo "FLAG{hidden_files_are_not_invisible}" > .secret_flag.txt

# ---------- C2 : tree + search ----------
for y in 2023 2024 2025; do
  for d in Recon Scanning Exploitation; do
    mkdir -p "Archive/$y/$d"
    for i in 1 2 3; do
      echo "Nothing interesting here ($y/$d/report_$i)." > "Archive/$y/$d/report_$i.txt"
    done
  done
done
echo "FLAG{ls_R_and_grep_are_my_friends}" > Archive/2024/Exploitation/report_2.txt

# ---------- C3 : workspace builder (validated by /opt/audit/verify_workspace.sh) ----------
cat > /opt/audit/verify_workspace.sh << 'EOT'
#!/bin/bash
W=/home/ctf/CTF_Linux/Workspace
fail() { echo "[-] Check failed: $1"; exit 1; }
for d in Recon Scanning Exploitation Reports Backup; do
  [ -d "$W/$d" ] || fail "directory Workspace/$d is missing"
done
T="$W/Recon/targets.txt"
[ -f "$T" ] || fail "Recon/targets.txt is missing"
[ "$(wc -l < "$T")" -eq 2 ] || fail "Recon/targets.txt must contain exactly 2 lines"
grep -qx "192.168.1.10" "$T" || fail "192.168.1.10 missing in targets.txt"
grep -qx "192.168.1.20" "$T" || fail "192.168.1.20 missing in targets.txt"
cmp -s "$T" "$W/Reports/targets.txt" || fail "Reports/targets.txt must be a copy of Recon/targets.txt"
[ -f "$W/Scanning/nmap_scan.txt" ] || fail "Scanning/nmap_scan.txt is missing"
[ ! -e "$W/Scanning/draft.txt" ] || fail "Scanning/draft.txt must not exist anymore (rename it)"
cmp -s "$T" "$W/Backup/targets.bak" || fail "Backup/targets.bak must be a copy of targets.txt"
echo "[+] Workspace validated!"
echo "FLAG{workspace_built_like_a_pro}"
EOT

# ---------- C4 : log analysis (count) ----------
mkdir -p Logs
cat > Logs/auth.log << 'EOT'
Nov 11 08:00:01 server sshd: Accepted password for admin
Nov 11 08:02:10 server sshd: Failed password for root
Nov 11 08:03:44 server sshd: Failed password for root
Nov 11 08:05:12 server sshd: Failed password for user1
Nov 11 08:06:30 server sshd: Failed password for root
Nov 11 08:10:45 server sshd: Accepted password for user2
Nov 11 08:12:09 server sshd: Failed password for root
Nov 11 08:15:20 server sshd: Failed password for admin
Nov 11 08:17:55 server sshd: Failed password for root
Nov 11 08:20:11 server sshd: Failed password for root
Nov 11 08:25:42 server sshd: Accepted password for admin
Nov 11 08:30:03 server sshd: Failed password for root
EOT

# ---------- C5 : locked vault ----------
mkdir -p Vault
echo "FLAG{permissions_decide_who_gets_in}" > Vault/flag.txt
cat > Vault/unlock.sh << 'EOT'
#!/bin/bash
chmod 400 /home/ctf/CTF_Linux/Vault/flag.txt
echo "Vault unlocked. Now read the flag file."
EOT
chmod 644 Vault/unlock.sh
chmod 000 Vault/flag.txt

# ---------- C6 / C7 : sudo and chown ----------
echo "FLAG{sudo_is_power_use_it_wisely}" > /opt/audit/classified.txt
echo "FLAG{chown_gives_you_ownership}"  > /opt/audit/owner_test.txt
chown root:root /opt/audit/classified.txt /opt/audit/owner_test.txt
chmod 600 /opt/audit/classified.txt /opt/audit/owner_test.txt

# ---------- C9 : disk usage ----------
for pair in alpha:1 bravo:2 charlie:6 delta:3 echo:4; do
  name="${pair%%:*}"; size="${pair##*:}"
  mkdir -p "Storage/$name"
  dd if=/dev/zero of="Storage/$name/data.bin" bs=1M count="$size" 2>/dev/null
  echo "Capacity report pending for $name." > "Storage/$name/info.txt"
done

# ---------- C10 : health report (validated by /opt/audit/verify_report.sh) ----------
cat > /opt/audit/verify_report.sh << 'EOT'
#!/bin/bash
R=/home/ctf/CTF_Linux/Report/health.txt
fail() { echo "[-] Check failed: $1"; exit 1; }
[ -f "$R" ] || fail "Report/health.txt not found"
[ "$(head -n 1 "$R")" = "$(hostname)" ] || fail "line 1 must be the hostname"
grep -q "load average" "$R" || fail "uptime output is missing"
grep -q "^Mem:" "$R" || fail "free -h output is missing"
grep -q "^Filesystem" "$R" || fail "df -h output is missing"
[ "$(wc -l < "$R")" -ge 6 ] || fail "report is too short"
echo "[+] Report validated!"
echo "FLAG{health_report_ready_for_deploy}"
EOT

# ---------- C12 : incident response ----------
cat > Logs/ssh_incident.log << 'EOT'
Nov 12 09:01:12 server sshd: Accepted password for admin from 192.168.1.20
Nov 12 09:03:45 server sshd: Failed password for user1 from 10.0.0.15
Nov 12 09:04:02 server sshd: Failed password for user1 from 10.0.0.15
Nov 12 09:04:19 server sshd: Accepted password for user1 from 10.0.0.15
Nov 12 09:10:31 server sshd: Failed password for test from 45.33.32.156
Nov 12 09:10:35 server sshd: Failed password for test from 45.33.32.156
Nov 12 09:10:39 server sshd: Failed password for test from 45.33.32.156
Nov 12 09:12:08 server sshd: Failed password for root from 45.33.32.156
Nov 12 09:12:11 server sshd: Failed password for root from 45.33.32.156
Nov 12 09:12:15 server sshd: Failed password for root from 45.33.32.156
Nov 12 09:12:19 server sshd: Failed password for root from 45.33.32.156
Nov 12 09:30:00 server sshd: Failed password for admin from 192.168.1.20
Nov 12 09:30:20 server sshd: Accepted password for admin from 192.168.1.20
Nov 12 09:41:02 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:05 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:08 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:11 server sshd: Failed password for admin from 185.220.101.7
Nov 12 09:41:14 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:17 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:20 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:23 server sshd: Failed password for admin from 185.220.101.7
Nov 12 09:41:26 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:29 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:41:32 server sshd: Failed password for root from 185.220.101.7
Nov 12 09:47:55 server sshd: Accepted password for root from 185.220.101.7
Nov 12 09:48:30 server sshd: Accepted password for user2 from 10.0.0.15
EOT

# ---------- C13 : system identification (Part 1) ----------
# Usage: sudo /opt/audit/verify_identity.sh <username> <hostname> <kernel_release>
cat > /opt/audit/verify_identity.sh << 'EOT'
#!/bin/bash
fail() { echo "[-] Check failed: $1"; exit 1; }
[ "$#" -eq 3 ] || fail "usage: sudo /opt/audit/verify_identity.sh <username> <hostname> <kernel_release>"
[ "$1" = "ctf" ] || fail "wrong username (hint: whoami)"
[ "$2" = "$(hostname)" ] || fail "wrong hostname (hint: hostname)"
[ "$3" = "$(uname -r)" ] || fail "wrong kernel release (hint: uname -r)"
echo "[+] Identity confirmed!"
echo "FLAG{know_your_system_first}"
EOT

# ---------- C14 : extract failed logins (Part 4, Exercise 4) ----------
# Reference copy of the log (root-only) so students cannot cheat by editing Logs/auth.log
cp Logs/auth.log /opt/audit/auth.log.ref
cat > /opt/audit/verify_failed.sh << 'EOT'
#!/bin/bash
R=/home/ctf/CTF_Linux/Results
fail() { echo "[-] Check failed: $1"; exit 1; }
[ -d "$R" ] || fail "directory Results is missing"
[ -f "$R/failed.log" ] || fail "Results/failed.log is missing"
cmp -s <(grep "Failed" /opt/audit/auth.log.ref) "$R/failed.log" \
  || fail "Results/failed.log must contain exactly the lines with 'Failed' from Logs/auth.log"
[ -f "$R/count.txt" ] || fail "Results/count.txt is missing"
[ "$(tr -d '[:space:]' < "$R/count.txt")" = "$(grep -c 'Failed' /opt/audit/auth.log.ref)" ] \
  || fail "Results/count.txt must contain only the number of failed attempts"
echo "[+] Analysis report validated!"
echo "FLAG{failed_logins_extracted}"
EOT

# ---------- C15 : confidential files (Part 5, Exercise 5) ----------
cat > /opt/audit/verify_company.sh << 'EOT'
#!/bin/bash
C=/home/ctf/CTF_Linux/Company
fail() { echo "[-] Check failed: $1"; exit 1; }
[ -d "$C/Public" ] || fail "directory Company/Public is missing"
[ -d "$C/Confidential" ] || fail "directory Company/Confidential is missing"
chk() { # file expected_mode
  [ -f "$1" ] || fail "$1 is missing"
  [ "$(stat -c %a "$1")" = "$2" ] || fail "$1 must have permissions $2 (currently $(stat -c %a "$1"))"
}
chk "$C/Public/information.txt" 644
chk "$C/Confidential/passwords.txt" 600
chk "$C/backup.sh" 755
echo "[+] Permissions validated!"
echo "FLAG{least_privilege_applied}"
EOT

# ---------- C16 : network identity (Part 7, Exercise 7) ----------
# Usage: sudo /opt/audit/verify_network.sh <ip_address> <default_gateway>
cat > /opt/audit/verify_network.sh << 'EOT'
#!/bin/bash
fail() { echo "[-] Check failed: $1"; exit 1; }
[ "$#" -eq 2 ] || fail "usage: sudo /opt/audit/verify_network.sh <ip_address> <default_gateway>"
IP="$(hostname -I | awk '{print $1}')"
GW="$(ip route | awk '/^default/ {print $3; exit}')"
[ "$1" = "$IP" ] || fail "wrong IP address (hint: ip addr or hostname -I)"
[ "$2" = "$GW" ] || fail "wrong default gateway (hint: ip route)"
echo "[+] Network identity confirmed!"
echo "FLAG{network_identity_confirmed}"
EOT

# ---------- C17 : CPU hog (Part 6, Exercise 6) ----------
# Usage: sudo /opt/audit/verify_cpu.sh <pid>
cat > /opt/audit/verify_cpu.sh << 'EOT'
#!/bin/bash
fail() { echo "[-] Check failed: $1"; exit 1; }
[ "$#" -eq 1 ] || fail "usage: sudo /opt/audit/verify_cpu.sh <pid>"
[[ "$1" =~ ^[0-9]+$ ]] || fail "the PID must be a number"
[ "$(ps -p "$1" -o user= 2>/dev/null | tr -d ' ')" = "root" ] || fail "PID $1 is not the process we are looking for"
ps -p "$1" -o args= 2>/dev/null | grep -q "backup_sync_worker" || fail "PID $1 is not the process we are looking for"
echo "[+] Rogue process identified!"
echo "FLAG{top_caught_the_cpu_hog}"
EOT

# ---------- ownership / permissions ----------
chown -R ctf:ctf "$BASE"
AUDIT_TOOLS="/opt/audit/verify_workspace.sh /opt/audit/verify_report.sh /opt/audit/verify_identity.sh /opt/audit/verify_failed.sh /opt/audit/verify_company.sh /opt/audit/verify_network.sh /opt/audit/verify_cpu.sh"
chown root:root /opt/audit /opt/audit/auth.log.ref $AUDIT_TOOLS
chmod 755 /opt/audit
chmod 600 /opt/audit/auth.log.ref
chmod 700 $AUDIT_TOOLS

# ---------- C8 : suspicious process (visible with ps aux) ----------
runuser -u ctf -- setsid nohup bash -c 'exec -a "FLAG{ps_aux_spotted_me}" sleep 86400' >/dev/null 2>&1 &

# ---------- C17 : CPU-hungry root process (visible with top / ps aux) ----------
setsid nohup nice -n 19 bash -c 'exec -a backup_sync_worker bash -c "while :; do :; done"' >/dev/null 2>&1 &

# ---------- C11 : hidden local web service (found with ss, queried with curl) ----------
cat > /root/httpd.py << 'PYEOF'
from http.server import BaseHTTPRequestHandler, HTTPServer

class H(BaseHTTPRequestHandler):
    def reply(self, code, body, headers=None, head=False):
        data = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        if not head:
            self.wfile.write(data)

    def route(self, head):
        if self.path == "/":
            self.reply(200, "Internal monitoring service. Nothing to see here.\n",
                       {"X-Hint": "Look at /status-9c2e"}, head)
        elif self.path == "/status-9c2e":
            self.reply(200, "FLAG{ss_and_curl_found_the_hidden_service}\n", None, head)
        else:
            self.reply(404, "Not found\n", None, head)

    def do_GET(self):
        self.route(False)

    def do_HEAD(self):
        self.route(True)

    def log_message(self, *args):
        pass

HTTPServer(("127.0.0.1", 31337), H).serve_forever()
PYEOF
chmod 600 /root/httpd.py
setsid nohup python3 /root/httpd.py >/dev/null 2>&1 &

ssh-keygen -A >/dev/null
mkdir -p /run/sshd
exec /usr/sbin/sshd -D -e
