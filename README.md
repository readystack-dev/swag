[![ReadyStack](https://readystack.dev/logo.svg)](https://readystack.dev)

**Stable, Open-source Releases, Automated** · [readystack.dev](https://readystack.dev)

[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-readystack%2Fswag-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/readystack/swag) [![Docker pulls](https://img.shields.io/docker/pulls/readystack/swag)](https://hub.docker.com/r/readystack/swag) [![Grade at release](https://img.shields.io/badge/grade%20at%20release-A%20%2894%25%29-2ea44f)](https://readystack.dev/products/swag) [![Signed: cosign](https://img.shields.io/badge/signed-cosign-2ea44f)](https://readystack.dev/keys/cosign.pub) ![SBOM: SPDX](https://img.shields.io/badge/SBOM-SPDX-2ea44f) ![Provenance: SLSA v1](https://img.shields.io/badge/provenance-SLSA%20v1-2ea44f) ![Offline rebuild: verified](https://img.shields.io/badge/offline%20rebuild-verified-2ea44f)

# SWAG: ReadyStack build kit

The offline build kit for the Docker image `readystack/swag:5.10.0-CE-ubuntu24.04-r12`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [5.10.0-CE-ubuntu24.04-r12](https://github.com/readystack-dev/swag/releases/tag/5.10.0-CE-ubuntu24.04-r12)
- Image: [`docker.io/readystack/swag:5.10.0-CE-ubuntu24.04-r12`](https://hub.docker.com/r/readystack/swag/tags), manifest digest `sha256:b2396ad6cf603a198aac3ddb7163f0a7e5c142650e9189648147eaa53edea4f1`
- Product page: https://readystack.dev/products/swag
- Source and build recipe: https://readystack.dev/products/swag/recipe
- Build trail: https://readystack.dev/products/swag/trail/5.10.0-CE-ubuntu24.04-r12
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=swag

## The image

A single container running nginx as the non-root user swag (uid 999) on ports 8080 and 8443, which you publish as 80 and 443. Everything is in /config, as in linuxserver's image: nginx (nginx.conf, ssl.conf, site-confs/, proxy-confs/), keys (the certificate nginx uses), etc/letsencrypt (certbot's accounts and certificates), dns-conf (DNS provider credentials), www (the default site), fail2ban and log. A certificate is requested at start only when /config holds none for your domain, and renewal is checked every 12 hours. fail2ban runs only when the container is granted NET_ADMIN.

## This release

- Docker Scout policy grade at release: **A** (94%), graded 2026-12-25 with `docker scout policy` (CLI 1.26.0, docker-default configuration).
  - Docker Scout counts 110 packages with copyleft licences (GPL, LGPL, MPL), 109 of them operating-system packages (it counts only packages whose licence it can read; the SBOM lists every component).
- Signed with ReadyStack's release key (fingerprint `04daa92344a52dbc`): https://readystack.dev/keys/cosign.pub.
- Runs as a non-root user (`swag`).
- Attestations on the image: an SPDX SBOM and SLSA provenance v1.
- Rebuilt from this kit with network egress blocked on 2026-12-25; the rebuilt image digest is the published one.
- Base: Ubuntu 24.04.

The current grade, measured again every day, is on https://readystack.dev/products/swag.

SWAG is distributed under its upstream licence (GPL-3.0-only AND Apache-2.0 AND BSD-2-Clause AND GPL-2.0-or-later); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [5.10.0-CE-ubuntu24.04-r12 release](https://github.com/readystack-dev/swag/releases/tag/5.10.0-CE-ubuntu24.04-r12): `ReadyStack-swag-5.10.0-CE-ubuntu24.04-r12.tar.gz` (398.6 MB), SHA-256 `d97fde2ac34433098061fe06dca456085497994a9f79997d64b1638427c91740`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-swag-5.10.0-CE-ubuntu24.04-r12.rebuild.json.sigstore ReadyStack-swag-5.10.0-CE-ubuntu24.04-r12.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-swag-5.10.0-CE-ubuntu24.04-r12.tar.gz
cd 5.10.0-CE-ubuntu24.04-r12
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-swag-5.10.0-CE-ubuntu24.04-r12.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/swag/recipe. The complete kit is the release download. Each release is a tag here. How to report a vulnerability: [SECURITY.md](SECURITY.md).

## About ReadyStack

**Stable, Open-source Releases, Automated.** ReadyStack releases popular open-source apps every week with every available critical and high security fix applied, plus full documentation, reference data, tests and a build recipe that recreates each release bit-for-bit. Each release is rebuilt from its pinned inputs with the network off, checked against its published digest, signed, and scanned and graded again every day. The images and build kits are free, and ReadyStack is soon to be a nonprofit.

[readystack.dev](https://readystack.dev) · [All products](https://readystack.dev/products.html) · [Build kits on GitHub](https://github.com/readystack-dev) · [Defect log](https://readystack.dev/defects.html) · contact@readystack.dev

— ReadyStack · https://readystack.dev
