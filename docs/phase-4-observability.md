# Phase 4: Observability

Status: complete (13 Dec 2026)

## Goal

Metrics, dashboards and alerting for the k3s cluster and demo services, proven with a deliberate break-and-fix drill.

## What was built

| Component | Detail |
|---|---|
| Stack | kube-prometheus-stack (Prometheus, Alertmanager, Grafana, kube-state-metrics, node-exporter), installed by the k3s Helm controller |
| Grafana | NodePort 30300, open to my IP only; admin password in Ansible Vault |
| Retention | 2 days, sized for the free-tier nodes |
| k3s tuning | etcd, controller-manager, scheduler and kube-proxy scrapes disabled (embedded in the k3s binary; avoids false "down" alerts) |
| Demo services | CPU and memory requests and limits added, so utilisation panels work |
| Alert | `DemoServiceDown`: any demo deployment with 0 available replicas for 1 minute, severity critical |

## Ansible

- `roles/monitoring`: firewalld port, HelmChart manifest (template), PrometheusRule (static file)
- `playbooks/platform.yml` now applies kong, demo_apps and monitoring
- `scripts/update-ssh-ip.sh` updates the rules for ports 22, 30080 and 30300

## Verification

- All 7 monitoring pods Running across both nodes
- Dashboards show per-pod CPU and memory for the `demo`, `kong` and `monitoring` namespaces
- Drill: the alert went Normal → Pending → Firing → Normal ([incident report](incident-001-orders-scaled-to-zero.md))

## Lessons learned

- A dashboard showing "No data" often means a missing input, not a broken tool: utilisation panels need pods to declare requests and limits.
- Prometheus only loads rules carrying the label its rule selector expects (`release: monitoring`).
- An alert's `for` period trades detection speed against false alarms; count it in time to detect.
- An alert nobody is notified about is only a dashboard.

## Next

Phase 5: extend the Ansible roles to Azure. Backlog: the AI ops assistant, now that real alerts exist to feed it.
