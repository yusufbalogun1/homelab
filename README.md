# Homelab

A small, fully automated platform lab built step by step and rebuildable from code: Linux, Ansible, k3s, an API gateway and observability.

## Architecture

- **Control machine:** MacBook Pro (Apple M2) running Ansible
- **rocky-01:** Rocky Linux 9 (aarch64) VM in UTM for Linux and Ansible practice
- **Cluster (Phase 2+):** k3s on Oracle Cloud Always Free Arm VMs
- **Cloud extension (Phase 5):** Azure

## Phases

| Phase | Focus | Status |
|---|---|---|
| 0 | Foundations: VM, SSH, networking, firewall, storage | Done |
| 1 | Ansible automation | Done |
| 2 | k3s cluster | Done |
| 3 | Demo services behind Kong | Done |
| 4 | Prometheus and Grafana | Done |
| 5 | Azure extension | Next |

## Docs

- [Phase 0: Foundations](docs/phase-0-foundations.md)
- [Phase 1: Automation](docs/phase-1-automation.md)
- [Phase 2: Cluster](docs/phase-2-cluster.md)
- [Phase 3: API gateway](docs/phase-3-gateway.md)
- [Phase 4: Observability](docs/phase-4-observability.md)
- [Incident 001: orders scaled to zero](docs/incident-001-orders-scaled-to-zero.md)
