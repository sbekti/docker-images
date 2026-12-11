# syntax=docker/dockerfile:1

FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd

ARG DEBIAN_FRONTEND=noninteractive

# krb5-user, ldap-utils and smbclient are for administration inside the container.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      krb5-user \
      ldap-utils \
      libsasl2-modules-gssapi-mit \
      openssl \
      samba-ad-dc \
      samba-ad-provision \
      smbclient \
 && rm -rf /var/lib/apt/lists/*

# DNS: 53 TCP/UDP
# Kerberos: 88 TCP/UDP
# RPC endpoint mapper: 135 TCP
# NetBIOS Name Service: 137 UDP
# NetBIOS Datagram Service: 138 UDP
# NetBIOS Session Service: 139 TCP
# LDAP: 389 TCP/UDP
# SMB: 445 TCP
# Kerberos password change: 464 TCP/UDP
# LDAPS: 636 TCP
# Global Catalog: 3268 TCP
# Global Catalog SSL: 3269 TCP
# RPC dynamic endpoints: 50000-50019 TCP
EXPOSE 53/tcp 53/udp 88/tcp 88/udp 135/tcp 137/udp 138/udp 139/tcp 389/tcp 389/udp 445/tcp 464/tcp 464/udp 636/tcp 3268/tcp 3269/tcp 50000-50019/tcp

VOLUME ["/var/lib/samba", "/etc/samba", "/run/samba"]

COPY --chmod=755 entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
