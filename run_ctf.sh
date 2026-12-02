#!/bin/bash
# Usage: ./run_ctf.sh [NUMBER_OF_STUDENTS] [FIRST_PORT]
# Example: ./run_ctf.sh 2 2201  -> ports 2201..2202, one isolated container per student
# Default: 2 students, 2 GB RAM each (fits comfortably on a 12 GB host).
# Override if needed:
#   MEMORY=1g MEMORY_SWAP=2g CPUS=0.5 ./run_ctf.sh 2 2201
set -e
N="${1:-2}"
START="${2:-2201}"
IMAGE="ctf-linux"
HOST_IP="$(hostname -I | awk '{print $1}')"
OUT="credentials.txt"

docker build -t "$IMAGE" .

echo "Student;Command;Password" > "$OUT"
for i in $(seq 1 "$N"); do
  PORT=$((START + i - 1))
  PASS="$(tr -dc 'a-z0-9' < /dev/urandom | head -c 8)"
  docker rm -f "ctf_$i" >/dev/null 2>&1 || true
  # NOTE: no "no-new-privileges" here, because the sudo challenges need it.
  docker run -d --name "ctf_$i" --hostname "ctf-$i" --init \
    -p "$PORT:22" \
    -e CTF_PASS="$PASS" \
    --memory "${MEMORY:-2g}" --memory-swap "${MEMORY_SWAP:-2g}" \
    --cpus "${CPUS:-1.0}" --pids-limit "${PIDS:-200}" \
    --restart unless-stopped \
    "$IMAGE" >/dev/null
  echo "student$i;ssh ctf@$HOST_IP -p $PORT;$PASS" >> "$OUT"

  # Wait until sshd accepts connections so students don't hit "connection refused".
  for _ in $(seq 1 30); do
    (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null && break
    sleep 0.5
  done
done

echo
column -s';' -t "$OUT"
echo
echo "Credentials saved in $OUT"
