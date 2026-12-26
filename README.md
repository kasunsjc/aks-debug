# AKS debug image

A Debian-based container image built on Docker Hardened Images (DHI), with
tools for troubleshooting Azure Kubernetes Service (AKS) networking and
processes from inside the cluster.

The image includes DNS tools (`dig`, `nslookup`), networking tools (`ip`,
`ping`, `nc`, `curl`, `wget`, `traceroute`, `mtr`, `socat`, `tcpdump` and
`netstat`), and general-purpose tools (`openssl`, `jq`, `ps`, `lsof`, `strace`
and `vi`). Run `kubectl` from your workstation; it is not included in the
image.

## Build and publish

Requirements: Docker, Docker Hardened Images registry access, an accessible
container registry, and `kubectl` configured for your AKS cluster. Authenticate
to DHI before building:

```sh
docker login dhi.io
export IMAGE=myregistry.azurecr.io/aks-debug:1.0
docker build -t "$IMAGE" .
docker run --rm -it "$IMAGE"
docker push "$IMAGE"
```

The image uses the Debian 13 `trixie-dev` DHI variant because it includes Bash
and APT for installing the troubleshooting tools. This variant runs as root,
which is required during package installation and enables the diagnostics
provided by this image. The final image includes the installed tools, not just
the DHI base.

Sign in to your registry before pushing (for Azure Container Registry, use
`az acr login --name myregistry`). Ensure AKS is authorized to pull the image,
or configure an appropriate Kubernetes image pull secret.

## Automated releases

The GitHub Actions release workflow runs on pushes to `main`. It uses
[Release Please](https://github.com/googleapis/release-please) and Conventional
Commits to open or update a release pull request. Merging that pull request
creates a GitHub release and publishes the image to Docker Hub with semantic
version tags (`1.2.3`, `1.2`, `1`) and `latest`.

Pull requests targeting `main` build the image with SBOM and provenance
attestations and scan it with Docker Scout. Release images are scanned before
publishing. Scout uses the Docker Hardened Image VEX advisories through the
provenance chain, avoiding Trivy false positives for vulnerabilities Docker has
assessed as not affecting its base image. Both scans fail on remaining HIGH or
CRITICAL vulnerabilities.

To enable publishing:

1. Create the `aks-debug` repository under your Docker Hub account.
2. Add repository Actions secrets named `DHI_USERNAME` and `DHI_TOKEN` for
   authenticating to `dhi.io`. Use your Docker ID and a personal access token,
   or your Docker organization namespace and an organization access token with
   read access to public repositories.
3. Add repository Actions secrets named `DOCKERHUB_USERNAME` and
   `DOCKERHUB_TOKEN` for publishing. Use a Docker Hub access token for the
   latter.
4. In **Settings → Actions → General**, allow GitHub Actions to create pull
   requests and grant read/write permissions to the workflow.
5. Use Conventional Commit messages: `feat:` creates a minor release, `fix:`
   creates a patch release, and a breaking change (for example, `feat!:` or a
   `BREAKING CHANGE:` footer) creates a major release. Other commit types do
   not trigger a release.

The release manifest starts at `0.1.0`; Release Please proposes the next version
based on eligible commits. No Docker Hub credentials are needed to create the
GitHub release itself. Forked pull requests do not receive repository secrets,
so their image validation requires a separately configured DHI mirror or
trusted validation workflow.

## Troubleshoot from a pod

Start a temporary pod in the namespace whose network access you want to test:

```sh
kubectl run aks-debug --namespace default --rm -it --restart=Never \
  --image="$IMAGE" -- bash
```

Inside the pod, for example:

```sh
dig kubernetes.default.svc.cluster.local
ip addr
nc -vz kubernetes.default.svc.cluster.local 443
curl -v https://example.com/
```

Exit the shell to remove the pod. If the command is interrupted and the pod
remains, delete it with `kubectl delete pod aks-debug -n default`.

The pod uses its own network namespace, service account, labels, and network
policy rules; its results may differ from an application's. Use the same
namespace and appropriate labels or configuration when reproducing an issue.
The image runs as root to support diagnostics; cluster admission policies may
block it. Packet capture and other operations may require additional Linux
capabilities or elevated privileges. Grant these only when necessary and
permitted, and remove the debug pod afterwards. Avoid putting credentials or
sensitive packet captures in the image or repository.