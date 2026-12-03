FROM mirror.gcr.io/library/postgres:17.12

# The upstream tag picks up the distribution's security fixes only when it is rebuilt. Install
# them now. The PostgreSQL packages come from the PGDG repository, so hold them: the upgrade then
# changes OS packages only. ICU stays within the Debian release, so its major version cannot
# change here.
#
# The upgrade must leave every user and group as it was, and postgres must keep 999:999,
# the IDs that own what it writes to its volumes. A package that adds a system user shifts the
# IDs of every user created after it, so the build fails if the user list changes.
RUN ids_before="$(cat /etc/passwd /etc/group | cksum)" && \
  apt-mark hold $(dpkg-query -W -f '${Package} ${Status}\n' | \
    awk '$NF == "installed" && $1 ~ /^(postgresql|libpq)/ {print $1}') && \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get -y upgrade && \
  rm -rf /var/lib/apt/lists/* && \
  [ "$(cat /etc/passwd /etc/group | cksum)" = "$ids_before" ] && \
  [ "$(id -u postgres):$(id -g postgres)" = "999:999" ] && \
  postgres --version | grep -q ' 17\.12 '

ARG BUILD_DATE
ARG VCS_REF
ARG VERSION
LABEL org.opencontainers.image.authors="UNB Libraries <libsupport@unb.ca>" \
  org.opencontainers.image.created="$BUILD_DATE" \
  org.opencontainers.image.description="postgres:17.12 with the distribution's current security updates." \
  org.opencontainers.image.licenses="PostgreSQL" \
  org.opencontainers.image.revision="$VCS_REF" \
  org.opencontainers.image.source="https://github.com/unb-libraries/docker-postgres" \
  org.opencontainers.image.title="postgres" \
  org.opencontainers.image.url="https://github.com/unb-libraries/docker-postgres" \
  org.opencontainers.image.vendor="University of New Brunswick Libraries" \
  org.opencontainers.image.version="$VERSION"
