FROM mirror.gcr.io/library/postgres:17-alpine

# The upstream tag picks up Alpine's security fixes only when it is rebuilt. Install them now.
# PostgreSQL itself is compiled into the image, so the upgrade cannot change it. A new ICU major
# version changes collation order and invalidates text indexes, so the build fails if one arrives.
#
# The upgrade must leave every user and group as it was, and postgres must keep 70:70,
# the IDs that own what it writes to its volumes. A package that adds a system user shifts the
# IDs of every user created after it, so the build fails if the user list changes.
# An upgraded busybox adds a klogd user (100:101); nothing here runs klogd, so the upgrade
# removes it again.
RUN ids_before="$(cat /etc/passwd /etc/group | cksum)" && \
  icu_before="$(apk info -v 2>/dev/null | sed -n 's/^icu-libs-\([0-9]*\)\..*/\1/p')" && \
  apk --no-cache upgrade && \
  (deluser klogd 2>/dev/null; delgroup klogd 2>/dev/null; true) && \
  icu_after="$(apk info -v 2>/dev/null | sed -n 's/^icu-libs-\([0-9]*\)\..*/\1/p')" && \
  [ "$icu_before" = "$icu_after" ] && \
  [ "$(cat /etc/passwd /etc/group | cksum)" = "$ids_before" ] && \
  [ "$(id -u postgres):$(id -g postgres)" = "70:70" ] && \
  postgres --version | grep -q ' 17\.'

ARG BUILD_DATE
ARG VCS_REF
ARG VERSION
LABEL org.opencontainers.image.authors="UNB Libraries <libsupport@unb.ca>" \
  org.opencontainers.image.created="$BUILD_DATE" \
  org.opencontainers.image.description="postgres:17-alpine with the distribution's current security updates." \
  org.opencontainers.image.licenses="PostgreSQL" \
  org.opencontainers.image.revision="$VCS_REF" \
  org.opencontainers.image.source="https://github.com/unb-libraries/docker-postgres" \
  org.opencontainers.image.title="postgres" \
  org.opencontainers.image.url="https://github.com/unb-libraries/docker-postgres" \
  org.opencontainers.image.vendor="University of New Brunswick Libraries" \
  org.opencontainers.image.version="$VERSION"
