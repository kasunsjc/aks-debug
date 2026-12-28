# AKS debug image

<p align="center">
  <img src="img/Kubernetes%20Container%20Discovery%20Badge.png" alt="Kubernetes Container Discovery badge" width="360">
</p>

Troubleshoot Azure Kubernetes Service (AKS) from inside the cluster without
installing tools in an application container. Start a temporary pod to check
whether a problem is DNS, network connectivity, TLS, or the application
response.

## Start a debug pod

Releases after `0.1.1` support `linux/amd64` and `linux/arm64`. Both variants
use the same image reference; Kubernetes pulls the variant that matches the
node. Full-version tags through `0.1.1` are `linux/amd64`-only. Only floating
tags updated by a release after `0.1.1` gain ARM64 support; older floating
tags can remain `linux/amd64`-only.

From your workstation, use `kubectl` with your AKS context. Replace `default`
with the namespace you want to test and `IMAGE` with an `aks-debug` image
reference your cluster can pull.

```sh
IMAGE='<dockerhub-user>/aks-debug:<tag>'
NAMESPACE=default
kubectl run aks-debug -n "$NAMESPACE" --rm -it --restart=Never \
  --image="$IMAGE" -- bash
```

Exit Bash to remove the pod. If the session is interrupted and the pod
remains, run `kubectl delete pod aks-debug -n "$NAMESPACE"` from your
workstation.

## What's included

| What you're checking | Tools | How they help |
| --- | --- | --- |
| DNS resolution | `dig`, `nslookup` | Check whether a Service or external hostname resolves and inspect the DNS reply. |
| Interfaces, routes, and sockets | `ip`, `ss`, `netstat` | Inspect pod addresses, routes, listening ports, and connections. |
| Reachability and network path | `ping`, `nc`, `traceroute`, `mtr` | Check ICMP or a specific TCP port, and investigate hops or packet loss where the network allows it. |
| HTTP and TLS | `curl`, `wget`, `openssl` | Check HTTP responses, retrieve content, and inspect TLS handshakes and certificates. |
| Packet-level diagnostics | `tcpdump`, `socat` | Capture traffic or test a socket with a controlled connection or relay. |
| Processes and open files | `ps`, `lsof`, `strace` | Inspect visible processes, see what they have open, and trace system calls when permitted. |
| Shell, JSON, and editing | `bash`, `jq`, `vi` | Run interactive checks, filter JSON responses, and edit temporary files. |

## Common checks

Run these inside the debug pod. Use a Service you can access; the examples
assume the default Kubernetes DNS domain, `cluster.local`.

```sh
# Can this pod resolve a Kubernetes Service?
dig kubernetes.default.svc.cluster.local

# Can it open a TCP connection to that Service?
nc -vz -w 5 kubernetes.default.svc.cluster.local 443

# Which interfaces, routes, and listening sockets does the pod actually have?
ip addr
ip route
ss -lnt
```

For an HTTPS endpoint, replace `example.com` with your hostname. A successful
TCP connection does not prove that TLS verification or the HTTP request works:

```sh
HTTPS_HOST=example.com
curl -v --max-time 10 "https://$HTTPS_HOST/"
openssl s_client -connect "$HTTPS_HOST:443" -servername "$HTTPS_HOST" \
  -verify_hostname "$HTTPS_HOST" -verify_return_error </dev/null
```

## Know what the pod can see

This is a separate pod: it does not see the application pod's processes or
traffic. Its labels, service account, and network policies can also differ
from the workload's, even in the same namespace. If a check passes here but
fails in the workload, compare those settings before ruling out a network
issue.

The image runs as root, so restricted namespaces may block it. Packet capture
and process tracing can require additional permissions; use only those
approved for your cluster. Do not commit packet captures or credentials.

## Release automation

Configure the repository Actions secret `RELEASE_PLEASE_TOKEN` with a
fine-grained personal access token that can access this repository and has
read and write permissions for Contents, Issues, and Pull requests. Release
Please uses this token to create release pull requests, so those pull requests
trigger the image build and vulnerability scan. The default `GITHUB_TOKEN`
does not trigger that validation workflow.

For image publishing, configure the repository Actions secret
`DOCKERHUB_USERNAME` with the Docker Hub login username whose personal namespace
contains the `aks-debug` image repository. Configure `DOCKERHUB_TOKEN` with that
account's Docker Hub access token, with push access to the repository. The
workflow uses the same username for login and the image namespace.

Pull requests and releases build and smoke-test both architectures. A HIGH
or CRITICAL Trivy finding on either variant blocks publishing. Each new
release publishes a multi-platform image index under its full-version, minor,
major, and `latest` tags, and verifies both platforms on every tag with
`docker buildx imagetools inspect`.