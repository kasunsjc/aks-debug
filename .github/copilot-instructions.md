# AKS debug image: repository instructions

- Always create a separate branch before making changes. Never commit or push
  directly to `main`. Preserve unrelated work and use Conventional Commit
  messages so Release Please can detect releasable changes.
- Keep the base image focused on general AKS diagnostics. Preserve Bash as
  the default command and document tool or usage changes in the [README](../README.md).
- Build and smoke-test both `linux/amd64` and `linux/arm64` when the Dockerfile
  or image workflows change. Keep the HIGH/CRITICAL Trivy gate on each
  variant; do not suppress findings or publish an unscanned rebuild.
- Preserve the Docker Hub image name and full-version, minor, major, and
  `latest` tags. Each tag must point to a multi-platform image index. Do not
  publish from a feature branch or expose registry credentials.
- Use the [issue-to-draft-PR skill](skills/github-issue-to-draft-pr/SKILL.md) for
  issue linking and Project tracking, and the
  [image-validation skill](skills/validate-debug-image/SKILL.md) for changes to
  the image or its workflows.
