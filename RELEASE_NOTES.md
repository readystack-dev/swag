# SWAG 5.10.0 — ReadyStack release `5.10.0-CE-ubuntu24.04-r6`

Generated 2026-12-13 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/swag:5.10.0-CE-ubuntu24.04-r6` (linux/amd64). Index digest `sha256:9c23e02aa70a1c242a85ae9c85f7e40d663a8278fdaca2b82627a8a2d167bbfa` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:a0ab27c38438baa0a694c79a38b45bb5f86165652201a4a0bd3a6dc57b7fd4c1` [`TARGET_DIGEST.txt`].
- **Upstream:** SWAG 5.10.0 built from source at `5.10.0-ls503` of https://github.com/linuxserver/docker-swag — upstream notes: https://github.com/linuxserver/docker-swag/releases/tag/5.10.0-ls503 [`docs/provenance/BUILD_RECIPE.json`].
- **Base image:** `ubuntu:24.04`; runtime user `swag`.
- **Build:** `source-rebuild-python`, compiled offline with `--network=none`.
- **Supersedes:** ReadyStack release `5.10.0-CE-ubuntu24.04-r5`.

## What changed in this release

- Upstream version unchanged (5.10.0); ReadyStack rebuild.
- SWAG 5.10.0 is unchanged from the release this supersedes (5.10.0-CE-ubuntu24.04-r5); this release rebuilds it. Changes: gcc-14-base moves from 14.2.0-4ubuntu2~24.04.1 to 14.2.0-4ubuntu2~24.04.2 (CVE-2026-102010, UBUNTU-CVE-2026-102010). Settings, ports and data volumes are those of 5.10.0-CE-ubuntu24.04-r5: replace the container with this image on the same volumes.

## Security status at release (measured 2026-12-13)

- **Docker Scout:** 0 fixable critical/high vulnerabilities; runs as `swag` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/swag:5.10.0-CE-ubuntu24.04-r6` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.
- **Before exposing this service:** /config/dns-conf holds your DNS provider's API credentials and /config/etc/letsencrypt your certificates' private keys: keep the volume private.
- **Before exposing this service:** --cap-add NET_ADMIN is optional and only for fail2ban: it lets the container change its own network namespace's firewall rules.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:a0ab27c38438baa0a694c79a38b45bb5f86165652201a4a0bd3a6dc57b7fd4c1`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 8 of 8 use cases passed (8 authored) against the running image [`docs/validation/test-results.json`].

## Known issues

- None found (reviewed by held semantic review (Claude) on 2026-12-13).

## Defects fixed

- 4 problems found before release and fixed before it shipped (4 by review); each is listed in `docs/defects/defects.json`.

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/swag:5.10.0-CE-ubuntu24.04-r6
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

