#!/bin/bash
# Teacher helper: build the image and export it as a file students can load
# without needing the Dockerfile or an internet connection.
#
# Usage: ./make_image_bundle.sh
# Output: ctf-linux-image.tar.gz
#
# Give students: run_local.sh + ctf-linux-image.tar.gz
set -e

IMAGE="ctf-linux"
OUT="ctf-linux-image.tar.gz"

docker build -t "$IMAGE" .

echo "[*] Saving image to $OUT (this can take a minute) ..."
docker save "$IMAGE" | gzip -9 > "$OUT"

echo "[+] Done: $OUT ($(du -h "$OUT" | cut -f1))"
echo "    Distribute run_local.sh together with $OUT."
