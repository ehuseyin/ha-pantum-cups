# Debian base on purpose: the Pantum driver is a Debian package built for x86-64 (amd64),
# and on ARM it needs the amd64 versions of its libraries (Debian multiarch) plus qemu-user.
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture amd64 \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      cups cups-filters cups-bsd cups-client cups-ipp-utils ghostscript poppler-utils \
      avahi-daemon dbus jq curl ca-certificates unzip qemu-user \
      libc6:amd64 libcups2:amd64 libcupsimage2:amd64 libstdc++6:amd64 \
      libgcc-s1:amd64 libusb-1.0-0:amd64 zlib1g:amd64 \
 && rm -rf /var/lib/apt/lists/*

COPY rootfs/ /
RUN chmod 755 /usr/local/bin/* \
 && printf 'ErrorLog stderr\nAccessLog stderr\nPageLog /data/page_log\n' >> /etc/cups/cups-files.conf

CMD ["/usr/local/bin/run.sh"]
