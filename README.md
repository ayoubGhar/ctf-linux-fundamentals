# CTF Linux Fundamentals — Operation NightWatch

A portable Debian Docker CTF for teaching Linux basics. Students SSH into an isolated container and solve 17 challenges (3050 points) covering navigation, files, grep, permissions, sudo, processes and networking.

## Quick start

```bash
./run_ctf.sh 3 2201   # 3 students, ports 2201-2203
```

This builds the image, starts one isolated container per student (512 MB / 1 CPU each by default), waits for SSH to come up, and writes the commands and passwords to `credentials.txt`. Override limits with e.g. `MEMORY=256m CPUS=0.5 ./run_ctf.sh 3`.

```bash
ssh ctf@<HOST_IP> -p <PORT>
```

## Documentation

- `STUDENT_GUIDE.md` — challenge brief, rules and objectives
- `TEACHER_SOLUTIONS.md` — instructor solutions and flags
