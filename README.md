# network-policies

![Version: 0.2.0](https://img.shields.io/badge/Version-0.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

Default-deny NetworkPolicies with explicit per-namespace allows

**Homepage:** <https://github.com/Gilk260/helm-network-policies>

## Usage

Consumed from git by tag (no Helm repository). Argo CD source:

```yaml
repoURL: https://github.com/Gilk260/helm-network-policies
path: .
targetRevision: v0.2.0
```

Enforcement relies on the cluster's NetworkPolicy controller (the K3s embedded
kube-router by default). With `--disable-network-policy`, every policy is a no-op.

## Design notes

- API server egress targets `nodeCIDRs:apiServerPort`: policies are evaluated after DNAT,
  so a rule on the `kubernetes` Service IP never matches.
- Traffic entering through a hostPort is DNATed to the pod, so in-cluster callers reach
  the pod port (use `fromAllNamespaces` / `toNamespaces`), not the node address.
- A pod can always talk to its own node (kubelet probes); webhooks called from the API
  server on another node need `fromNodes`.

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| Gilk | <Gilk260@gmail.com> |  |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| apiServerPort | int | `6443` | API server port on the nodes. Egress targets nodeCIDRs on this port, not the `kubernetes` Service IP: kube-router evaluates policies after DNAT. |
| monitoring.namespace | string | `"victoria-metrics"` | Namespace of the metrics scraper, allowed to reach every listed namespace. |
| namespaces | object | `{}` | Namespaces to isolate, as a map of namespace name to options. Every listed namespace gets default-deny plus DNS, same-namespace, monitoring and ACME solver allows. Options: `fromTraefik: [ports]`, `fromNamespaces: [{namespace, ports}]`, `fromAllNamespaces: [ports]`, `fromNodes: [ports]` (API server webhooks), `fromCIDRs: [{cidrs, ports, protocol}]`, `toNamespaces: [{namespace, ports}]`, `toCIDRs: [{cidrs, ports, protocol}]` (`cidrs: nodeCIDRs` reuses that list), `apiServer: true`, `internet: [ports]` (0.0.0.0/0 minus privateCIDRs), `allClusterEgress: true`. Every rule applies to the whole namespace unless it carries a `podSelector` (a label selector: `matchLabels` / `matchExpressions`), which limits it to the matching pods. List items (`fromNamespaces`, `fromCIDRs`, `toNamespaces`, `toCIDRs`) take `podSelector` directly. The ports and boolean options also take a map of named rules, `{<name>: {ports, protocol, podSelector}}` (booleans: only `podSelector`), rendered as one policy per name; in that form, omitting `ports` opens every port and protocol. Example: `internet: {web: {ports: [443], podSelector: {matchExpressions: [{key: app, operator: NotIn, values: [torrent]}]}}}`. Policies add up: a namespace-wide rule cannot be narrowed by a pod-scoped one. Only list a namespace once it exists: a policy in a missing namespace fails the sync. |
| nodeCIDRs | list | `[]` | Node addresses. Used for API server egress and for webhook calls coming from the API server on another node. Prefer node /32s over a whole LAN. |
| privateCIDRs | list | `["10.0.0.0/8","172.16.0.0/12","192.168.0.0/16"]` | Ranges excluded from `internet` egress, so pods cannot reach the LAN. |
| traefik.namespace | string | `"traefik"` | Namespace of the ingress controller (source of `fromTraefik`). |
| traefik.selector | object | `{"app.kubernetes.io/name":"traefik"}` | Labels selecting the ingress controller pods. |

## License

Apache License 2.0. See [LICENSE](LICENSE).
