# docker-postgres

`ghcr.io/unb-libraries/postgres` is the upstream `postgres` image with the distribution's
current security updates installed. It builds one image per branch, and each branch is
named after the upstream tag it wraps and publishes that same tag. This branch builds
`ghcr.io/unb-libraries/postgres:17-alpine` from `mirror.gcr.io/library/postgres:17-alpine`.

The server release is the upstream image's own. The build installs only operating-system
package updates, and it fails if they would change the server version.

## Why

An upstream tag picks up a distribution security fix only when its maintainers rebuild it. This
image picks it up whenever it is built, so a fix reaches the cluster in one build and a roll.

## Rolling out a fix

`image-mgr` in `unb-libraries/kubernetes-metadata` treats this as a base image. When the
upstream tag moves, `image-mgr stale` lists this branch. When a scan finds a fixable
vulnerability, `image-mgr cascade --fixable` rebuilds it and re-creates the workloads that run
it, dev first. To rebuild and roll it by hand:

```sh
image-mgr cascade --refresh ghcr.io/unb-libraries/postgres:17-alpine
```

## When the distribution has no fix yet

Patch this branch and remove the patch once the distribution ships the fix:

- install the fixed package from a newer repository, pinned to its version; or
- rebuild the package from source in an extra build stage and install it from a local
  repository, as `unb-libraries/docker-nginx-php` commit 13fcfff did for php84.

## Adding an upstream tag

Create a branch named after the tag, set `FROM` and the version check in the `Dockerfile`, and
push it.
