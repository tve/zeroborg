FROM debian:trixie-backports

RUN \
  apt-get update &&\
  apt-get install -y wget procps iputils-ping iproute2 tini gettext-base &&\
  rm -rf /var/lib/apt/lists/*

RUN \
  wget -q -O /usr/bin/borg https://github.com/borgbackup/borg/releases/download/2.0.0b20/borg-linux-glibc235-x86_64-gh &&\
  chown root:root /usr/bin/borg &&\
  chmod 755 /usr/bin/borg

RUN \
  cd /usr/local/bin &&\
  wget -q -O - https://github.com/Barre/ZeroFS/releases/download/v1.0.4/zerofs-pgo-multiplatform.tar.gz |\
  tar zxf - zerofs-linux-amd64-pgo &&\
  mv zerofs-linux-amd64-pgo zerofs &&\
  chmod +x zerofs
RUN mkdir -p /mnt/zerofs /var/cache/zerofs

COPY runit.sh zerofs.toml /root
ENTRYPOINT ["/bin/tini", "-vv", "-g", "--", "/root/runit.sh"]

