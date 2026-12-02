#!/bin/bash
# Run the CTF locally on the student's own machine.
# Only 127.0.0.1 (localhost) is exposed, so nobody else on the network can reach it.
#
# Usage: ./run_local.sh [PORT] [PASSWORD]
#   ./run_local.sh                    -> port 2222, password "student"
#   ./run_local.sh 2222 mypassword    -> custom port/password
#
# Needs Docker installed and running.
set -e

PORT="${1:-2222}"
PASS="${2:-student}"
IMAGE="ctf-linux"
NAME="ctf_local"

if ! command -v docker >/dev/null 2>&1; then
  echo "[-] Docker is not installed."
  echo "    Install Docker Desktop (Windows/macOS) or Docker Engine (Linux), then retry."
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "[-] Docker is installed but not running. Start Docker and retry."
  exit 1
fi

# Load the pre-built image if present, otherwise build from the Dockerfile.
if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  if [ -f "ctf-linux-image.tar.gz" ]; then
    echo "[*] Loading image from ctf-linux-image.tar.gz ..."
    gunzip -c ctf-linux-image.tar.gz | docker load
  elif [ -f "Dockerfile" ]; then
    echo "[*] Building image (first run only, may take a few minutes) ..."
    docker build -t "$IMAGE" .
  else
    echo "[-] No pre-built image and no Dockerfile found in this folder."
    exit 1
  fi
fi

# Remove a previous local container, if any.
docker rm -f "$NAME" >/dev/null 2>&1 || true

# Bind to localhost only: -p 127.0.0.1:PORT:22
docker run -d --name "$NAME" --hostname "ctf-local" --init \
  -p "127.0.0.1:${PORT}:22" \
  -e CTF_PASS="$PASS" \
  --memory "${MEMORY:-2g}" --memory-swap "${MEMORY_SWAP:-2g}" \
  --cpus "${CPUS:-1.0}" --pids-limit "${PIDS:-200}" \
  "$IMAGE" >/dev/null

# Wait until sshd is accepting connections.
for _ in $(seq 1 30); do
  (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null && break
  sleep 0.5
done

echo
echo "=============================================="
echo "  Operation NightWatch is running locally"
echo "=============================================="
echo "  Connect : ssh ctf@127.0.0.1 -p $PORT"
echo "  Password: $PASS"
echo
echo "  First step: cd ~/CTF_Linux && cat README.txt"
echo
echo "  Stop    : docker stop $NAME"
echo "  Restart : docker start $NAME   (WARNING: wipes all progress)"
echo "  Reset   : docker rm -f $NAME && ./run_local.sh $PORT $PASS"
echo "  Pause   : docker pause $NAME   (keeps progress)"
echo "  Resume  : docker unpause $NAME"
echo "=============================================="
