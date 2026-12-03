# unitus

[![Image build](https://github.com/arqop/docker-unitus/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-unitus/actions/workflows/publish.yml)

The Dockerfiles, Compose sample, and documentation in this repository are MIT licensed (see `LICENSE`). The upstream daemon binaries retain their upstream license; the upstream license text is included at `/usr/share/doc/unitus/upstream-COPYING` in the image and in `licenses/upstream-COPYING` here.

Runtime image for the official unitus daemon using upstream prebuilt binaries. No coin source compilation.

- Source: https://github.com/WikiMin3R/Unitus-Nouveau
- Release: 13.15.1
- Image: `ghcr.io/arqop/unitus:v13.15.1-arqop1` (`linux/amd64`)
- Runtime: UID/GID 10001, home `/home/unitus`, data `/home/unitus/.unitus`
- P2P `50605`; RPC `50604` remains container-local.

## Run

Copy `compose.yaml` and `unitus.conf.example` to a host directory, rename the example to `unitus.conf`, then run `docker compose up -d`. The config must be readable by UID 10001 and the data directory writable by UID 10001. For a config without secrets, mode 0644 works; otherwise arrange readable ownership and restrictive permissions.

The config explicitly binds P2P to IPv4 `0.0.0.0`. A published port alone does not make a daemon listen on an external interface. The sample does not publish RPC. RPC loopback is used by the CLI healthcheck.

## Publish

The Dockerfile pins and SHA-256 verifies each upstream binary archive (both Unitus binaries are verified separately). Push a version tag such as `v13.15.1` to build and publish the version plus `latest` to GHCR. The daemon runs directly as the entrypoint; it uses the matching home and data paths without a wrapper script.

## RPC credentials and access

The daemon reads unique `UNITUS_RPC_USER` and `UNITUS_RPC_PASSWORD` values from the parent `/mnt/disk6/arqop/.env` through read-only Compose secrets. Its entrypoint applies them to `/home/unitus/.unitus/unitus.conf` at startup and keeps that file at mode 0600. RPC is restricted to loopback and the dedicated `10.240.24.0/24` backend network; RPC is not published on the host. P2P remains published on the coin's existing port. To rotate credentials, update those two values in the root `.env` and recreate `unitus` with `docker compose up -d unitus` from `/mnt/disk6/arqop`; a plain container restart does not refresh Compose secrets.
