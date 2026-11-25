# SWAG: ReadyStack build kit

The offline build kit for the Docker image `readystack/swag:5.10.0-CE-ubuntu24.04-r1`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [5.10.0-CE-ubuntu24.04-r1](https://github.com/readystack-dev/swag/releases/tag/5.10.0-CE-ubuntu24.04-r1)
- Image: [`docker.io/readystack/swag:5.10.0-CE-ubuntu24.04-r1`](https://hub.docker.com/r/readystack/swag/tags), manifest digest `sha256:9a4207e17f5434a4c37594fc0d65b717d983d597375c771cc9e67d79899d4eb9`
- Product page: https://readystack.dev/products/swag
- Source and build recipe: https://readystack.dev/products/swag/recipe
- Build trail: https://readystack.dev/products/swag/trail/5.10.0-CE-ubuntu24.04-r1
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=swag

## The image

A single container running nginx as the non-root user swag (uid 999) on ports 8080 and 8443, which you publish as 80 and 443. Everything is in /config, as in linuxserver's image: nginx (nginx.conf, ssl.conf, site-confs/, proxy-confs/), keys (the certificate nginx uses), etc/letsencrypt (certbot's accounts and certificates), dns-conf (DNS provider credentials), www (the default site), fail2ban and log. A certificate is requested at start only when /config holds none for your domain, and renewal is checked every 12 hours. fail2ban runs only when the container is granted NET_ADMIN.

## This release

- Docker Scout policy grade at release: **A** (94%), graded 2026-11-25 with `docker scout policy` (CLI 1.26.0, docker-default configuration).
  - Docker Scout counts 110 packages with copyleft licences (GPL, LGPL, MPL), 109 of them operating-system packages (it counts only packages whose licence it can read; the SBOM lists every component).
- Signed with ReadyStack's release key (fingerprint `04daa92344a52dbc`): https://readystack.dev/keys/cosign.pub.
- Runs as a non-root user (`swag`).
- Attestations on the image: an SPDX SBOM and SLSA provenance v1.
- Rebuilt from this kit with network egress blocked on 2026-11-25; the rebuilt image digest is the published one.
- Base: Ubuntu 24.04.

The current grade, measured again every day, is on https://readystack.dev/products/swag.

SWAG is distributed under its upstream licence (GPL-3.0-only AND Apache-2.0 AND BSD-2-Clause AND GPL-2.0-or-later); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [5.10.0-CE-ubuntu24.04-r1 release](https://github.com/readystack-dev/swag/releases/tag/5.10.0-CE-ubuntu24.04-r1): `ReadyStack-swag-5.10.0-CE-ubuntu24.04-r1.tar.gz` (390.8 MB), SHA-256 `7dbe8d5c29ee6f6cde0878b85eba91a13162bada2320142ffa51c87d7cf73fe8`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-swag-5.10.0-CE-ubuntu24.04-r1.rebuild.json.sigstore ReadyStack-swag-5.10.0-CE-ubuntu24.04-r1.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-swag-5.10.0-CE-ubuntu24.04-r1.tar.gz
cd 5.10.0-CE-ubuntu24.04-r1
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-swag-5.10.0-CE-ubuntu24.04-r1.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/swag/recipe. The complete kit is the release download. Each release is a tag here.

— ReadyStack · https://readystack.dev
