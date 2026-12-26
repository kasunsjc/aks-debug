# AKS debug image

An Alpine Linux-based container image with tools for troubleshooting Azure
Kubernetes Service (AKS) networking and processes from inside the cluster.

The image includes DNS tools (`dig`, `nslookup`), networking tools (`ip`,
`ping`, `nc`, `curl`, `wget`, `traceroute`, `mtr`, `socat`, `tcpdump` and
`netstat`), and general-purpose tools (`openssl`, `jq`, `ps`, `lsof`, `strace`
and `vi`). Run `kubectl` from your workstation; it is not included in the
image.

## Build and publish

Requirements: Docker, an accessible container registry, and `kubectl`
configured for your AKS cluster.

```sh
export IMAGE=myregistry.azurecr.io/aks-debug:1.0
docker build --pull -t "$IMAGE" .
docker run --rm -it "$IMAGE"
docker push "$IMAGE"
```

The image uses Alpine Linux 3.24 and applies available base package updates
before installing Bash and the troubleshooting tools. Alpine uses musl rather
than glibc, so externally supplied diagnostic binaries must be compatible with
musl or statically linked. The image runs as root to support diagnostics.

Sign in to your registry before pushing (for Azure Container Registry, use
`az acr login --name myregistry`). Ensure AKS is authorized to pull the image,
or configure an appropriate Kubernetes image pull secret.

## Automated releases

The GitHub Actions release workflow runs on pushes to `main`. It uses
[Release Please](https://github.com/googleapis/release-please) and Conventional
Commits to open or update a release pull request. Merging that pull request
creates a GitHub release and publishes the image to Docker Hub with semantic
version tags (`1.2.3`, `1.2`, `1`) and `latest`.

Pull requests targeting `main` build the image and scan it with Trivy. Release
images are also scanned before Docker Hub login or publishing. Both scans fail
on HIGH or CRITICAL vulnerabilities. To run the same severity gate locally:

```sh
trivy image --severity HIGH,CRITICAL --exit-code 1 "$IMAGE"
```

To enable publishing:

1. Create the `aks-debug` repository under your Docker Hub account.
2. Add repository Actions secrets named `DOCKERHUB_USERNAME` and
   `DOCKERHUB_TOKEN` for publishing. Use a Docker Hub access token for the
   latter.
3. In **Settings → Actions → General**, allow GitHub Actions to create pull
   requests and grant read/write permissions to the workflow.
4. Use Conventional Commit messages: `feat:` creates a minor release, `fix:`
   creates a patch release, and a breaking change (for example, `feat!:` or a
   `BREAKING CHANGE:` footer) creates a major release. Other commit types do
   not trigger a release.

The release manifest starts at `0.1.0`; Release Please proposes the next version
based on eligible commits. Docker Hub credentials are only required to publish
the image. Pull request image validation uses a public base image and does not
require repository secrets.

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