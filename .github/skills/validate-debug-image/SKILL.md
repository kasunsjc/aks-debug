---
name: validate-debug-image
description: Validate aks-debug Dockerfile, tool, or workflow changes on linux/amd64 and linux/arm64 with Bash smoke tests, per-platform Trivy scans, and release index inspection.
---

# Validate the AKS debug image

- Use the [shared build and scan action](../../actions/build-and-scan-image/action.yml)
  as the source of truth for both [PR validation](../../workflows/validate.yml)
  and [release publishing](../../workflows/release.yml).
- For a local multi-platform build, use a Docker Engine with the containerd
  image store and native or emulated support for both platforms:

  ```sh
  docker buildx build --pull --load --platform linux/amd64,linux/arm64 \
    --tag aks-debug:local .
  ```

- Run Bash and representative tools such as `dig`, `curl`, `ip`, and `jq` on
  each platform with `docker run --platform`. Verify that `uname -m` reports
  `x86_64` for amd64 and `aarch64` for arm64. Export each variant separately
  with `docker image save --platform` and scan each archive with
  `trivy image --input <archive> --severity HIGH,CRITICAL --exit-code 1`.
- If the local Docker store cannot load both variants together, test each
  platform under a distinct local tag and use PR CI to verify the combined
  build. Report any platform or check that could not be verified.
- After an authorized release, run `docker buildx imagetools inspect` on
  the full-version, minor, major, and `latest` tags. Confirm each index
  lists `linux/amd64` and `linux/arm64`. Never update release tags just to
  test the pipeline.
