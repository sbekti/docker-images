# syntax=docker/dockerfile:1

FROM debian:13-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

ARG DEBIAN_FRONTEND=noninteractive
ARG SAMBA_MIN_VERSION=2:4.24.5

RUN printf '%s\n' \
      'deb http://deb.debian.org/debian trixie-backports main' \
      > /etc/apt/sources.list.d/trixie-backports.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends -t trixie-backports \
      ca-certificates \
      samba-ad-dc \
      samba-ad-provision \
      samba-common-bin \
      winbind \
 && installed_version="$(dpkg-query -W -f='${Version}' samba)" \
 && if ! dpkg --compare-versions "${installed_version}" ge "${SAMBA_MIN_VERSION}"; then \
      echo "Samba ${installed_version} is older than required ${SAMBA_MIN_VERSION}." >&2; \
      exit 1; \
    fi \
 && rm -f /etc/samba/smb.conf \
 && rm -rf /var/lib/apt/lists/*

COPY --chmod=755 rodc-state-check.py /usr/local/sbin/rodc-state-check
COPY --chmod=755 entrypoint.sh /entrypoint.sh

RUN if /usr/local/sbin/rodc-state-check >/dev/null 2>&1; then \
      echo "RODC state validation unexpectedly accepted an empty image." >&2; \
      exit 1; \
    fi

VOLUME ["/var/lib/samba", "/etc/samba", "/run/samba"]

EXPOSE 135/tcp 389/tcp 389/udp 50000-50019/tcp

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD ["/entrypoint.sh", "healthcheck"]

ENTRYPOINT ["/entrypoint.sh"]
CMD ["run"]
