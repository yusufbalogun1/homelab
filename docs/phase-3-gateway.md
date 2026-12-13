# Phase 3: API gateway

Status: complete (13 Dec 2026)

## Goal

Two demo services behind a Kong API gateway on the k3s cluster, with API key authentication and rate limiting, reachable over the internet from one IP only.

## How it works

~~~
Mac (my IP only) --> OCI security list :30080 --> any node (NodePort)
  --> Kong gateway --> key-auth + rate-limit --> orders / payments services
~~~

| Component | Detail |
|---|---|
| Kong | `kong/ingress` Helm chart (Kong 3.9.5), installed by the k3s Helm controller from a manifest Ansible copies to the server |
| Proxy | NodePort 30080 on both nodes; firewalld and the OCI security list open it to my IP only |
| Services | `orders` and `payments`, 2 replicas each (traefik/whoami) |
| Routing | Ingress `/orders` and `/payments` with path stripping |
| Auth | `key-auth` plugin with `hide_credentials: true`; consumer `demo-client` |
| Rate limit | 5 requests per minute per consumer |
| Secret | API key generated with `openssl rand`, stored in Ansible Vault, rendered into a Kubernetes Secret by a template |

## Ansible

- `roles/kong`: opens 30080/tcp in firewalld and deploys the HelmChart manifest
- `roles/demo_apps`: templates the namespace, deployments, services, plugins, consumer, secret and ingress
- `playbooks/platform.yml`: applies both roles to the `k3s` group
- `scripts/update-ssh-ip.sh`: OCI CLI script that points the port 22 and 30080 rules at my current public IP

## Verification

| Test | Result |
|---|---|
| Request without a key | 401 |
| Request with a key | 200; Kong identifies `demo-client` |
| 7 rapid requests | 5 × 200, then 429 |
| Key forwarded to backend | No (after `hide_credentials`) |
| External call through oci-01 and oci-02 | Both route correctly |

## Lessons learned

- k3s can install Helm charts from a manifest file, so Ansible only needs to copy one file; no Helm client required.
- By default, key-auth forwards the client's key to the backend; `hide_credentials: true` stops that.
- A NodePort answers on every node, so any node's public IP reaches the gateway.
- My home IP changed three times in a month; scripting the security-list update with the OCI CLI turned a console chore into one command.

## Next

Phase 4: Prometheus and Grafana dashboards, one alert rule, and a deliberate break-and-fix drill.
