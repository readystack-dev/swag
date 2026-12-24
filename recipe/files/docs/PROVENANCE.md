# Provenance — SWAG (`5.10.0-CE-ubuntu24.04-r11`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/linuxserver/docker-swag
- Revision built: `5.10.0-ls503` (commit `ff97d5dd935c583300a15cc77b77b4c457da838a`)
- Source tree: `b8940a29f1bf74e97e31b5fafda9240ff496e094b57d146cf8afaa5dac2348b6` over 152 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-python`; base image `ubuntu:24.04`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1798106659` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/swag:5.10.0-CE-ubuntu24.04-r11` — index digest `sha256:9de3df46007d7a5ba3f9e3224ad4f3baf01949d7b3851687d47900c587ddb6c4` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:33b515682497d251624d91910ab4b50ec202ac12ef7d58f28aa9539d126ef126` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/swag:5.10.0-CE-ubuntu24.04-r11`

## Pinned inputs, and why

- 36 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 2, image digests 1, language runtimes and toolchains 1, dependency versions readystack sets 15, files the vendor stage downloads 3, pins in the kit's dockerfiles 8, readystack's build engine 2, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-swag-5.10.0-CE-ubuntu24.04-r11.trail.json`, published beside this archive and signed with the release key (`ReadyStack-swag-5.10.0-CE-ubuntu24.04-r11.trail.json.sigstore`), and readable at https://readystack.dev/products/swag/trail/5.10.0-CE-ubuntu24.04-r11.

