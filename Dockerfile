FROM mirror.gcr.io/library/postgres:17.12

# The upstream tag picks up the distribution's security fixes only when it is rebuilt. Install
# them now. The PostgreSQL packages come from the PGDG repository, so hold them: the upgrade then
# changes OS packages only. ICU stays within the Debian release, so its major version cannot
# change here.
RUN apt-mark hold $(dpkg-query -W -f '${Package} ${Status}\n' | \
    awk '$NF == "installed" && $1 ~ /^(postgresql|libpq)/ {print $1}') && \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get -y upgrade && \
  rm -rf /var/lib/apt/lists/* && \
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
