FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      openssh-server sudo python3 procps iproute2 iputils-ping curl \
      less nano ca-certificates util-linux \
    && rm -rf /var/lib/apt/lists/*

# Unprivileged student account
RUN useradd -m -s /bin/bash ctf \
 && mkdir -p /run/sshd \
 && printf '%s\n' \
      'PermitRootLogin no' \
      'PasswordAuthentication yes' \
      'AllowUsers ctf' \
      'AllowTcpForwarding no' \
      'X11Forwarding no' \
      'PrintMotd yes' >> /etc/ssh/sshd_config

# Very limited sudo rights (exact commands only) - used by the Permissions challenges
RUN printf '%s\n' \
      'ctf ALL=(root) NOPASSWD: /usr/bin/cat /opt/audit/classified.txt' \
      'ctf ALL=(root) NOPASSWD: /usr/bin/chown ctf /opt/audit/owner_test.txt' \
      'ctf ALL=(root) NOPASSWD: /opt/audit/verify_workspace.sh' \
      'ctf ALL=(root) NOPASSWD: /opt/audit/verify_report.sh' \
      'ctf ALL=(root) NOPASSWD: /opt/audit/verify_identity.sh *' \
      'ctf ALL=(root) NOPASSWD: /opt/audit/verify_failed.sh' \
      'ctf ALL=(root) NOPASSWD: /opt/audit/verify_company.sh' \
      'ctf ALL=(root) NOPASSWD: /opt/audit/verify_network.sh *' \
      'ctf ALL=(root) NOPASSWD: /opt/audit/verify_cpu.sh *' \
      > /etc/sudoers.d/ctf \
 && chmod 440 /etc/sudoers.d/ctf

COPY entrypoint.sh /entrypoint.sh
RUN chmod 700 /entrypoint.sh

EXPOSE 22
ENTRYPOINT ["/entrypoint.sh"]
