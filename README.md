# CTF Linux Fundamentals : Operation NightWatch

A portable Debian Docker CTF for teaching Linux basics. Students SSH into an isolated container and solve 17 challenges covering navigation, files, grep, permissions, sudo, processes and networking.

## Recommended: run it on each student's own machine

This keeps the instructor's machine completely private. Each student runs their own isolated copy and connects over `127.0.0.1` only.

**Student prerequisites:** Docker Desktop (Windows/macOS) or Docker Engine (Linux), installed and running.

```bash
./run_local.sh          # port 2222, password "student"
```

Then connect locally:

```bash
ssh ctf@127.0.0.1 -p 2222
```

The port is published on **localhost only**, so no one else on the network can reach the student's container, and the student never touches the instructor's machine.

Useful commands:

| Action | Command |
|---|---|
| Stop (progress is lost on next start) | `docker stop ctf_local` |
| Pause without losing progress | `docker pause ctf_local` |
| Resume | `docker unpause ctf_local` |
| Reset the whole challenge | `docker rm -f ctf_local && ./run_local.sh` |

## Distributing to students without the source

On the instructor machine, build and export a single image file:

```bash
./make_image_bundle.sh        # produces ctf-linux-image.tar.gz
```

Give students **`run_local.sh`** and **`ctf-linux-image.tar.gz`** (plus this README). `run_local.sh` loads the bundled image automatically, so students do not need the Dockerfile or internet access.

## Instructor-hosted mode (classroom LAN)

Only use this if students cannot run Docker themselves. It exposes SSH ports on the instructor's machine.

```bash
./run_ctf.sh 2 2201   # 2 students, ports 2201-2202 (default)
```

This builds the image, starts one isolated container per student (2 GB RAM / 1 CPU each by default), waits for SSH to come up, and writes the commands and passwords to `credentials.txt`. Override limits with e.g. `MEMORY=1g CPUS=0.5 ./run_ctf.sh 2`.

```bash
ssh ctf@<HOST_IP> -p <PORT>
```

## Documentation

- `STUDENT_GUIDE.md` : challenge brief, rules and objectives
- `TEACHER_SOLUTIONS.md` : instructor solutions and flags
