# Incident 001: orders service unavailable (planned drill)

| Field | Detail |
|---|---|
| Date | 13 Dec 2026 |
| Type | Planned break-and-fix drill |
| Severity | Critical (service fully unavailable) |
| Service | `orders` (namespace `demo`), behind Kong route `/orders` |
| Detected by | Prometheus alert `DemoServiceDown`, viewed in Grafana |
| Incident owner | Yusuf Balogun |
| Status | Resolved |

## Summary

The `orders` deployment was scaled to zero replicas, simulating an accidental change. With no pods available, Kong had no backend for `/orders`. The `DemoServiceDown` alert detected the outage and fired about two minutes later. The deployment was scaled back to two replicas and the service recovered within a minute.

## Timeline (WAT, UTC+1)

| Time | Event |
|---|---|
| 12:37 | Baseline check: `/orders` returns 200 |
| 12:37 | Break: `kubectl -n demo scale deployment orders --replicas=0` |
| 12:38 | Alert moves to Pending (condition true, waiting out the 1-minute `for` period) |
| 12:39 | Alert Firing: `deployment="orders"` reports 0 available replicas |
| 12:40 | Fix: deployment scaled back to 2 replicas |
| 12:41 | Service healthy; alert back to Normal |

## Impact

- `/orders` unavailable for about 3–4 minutes; Kong returns 503 when a route has no healthy backend.
- `/payments` unaffected.

## Detection

| Measure | Value |
|---|---|
| Time to detect | about 2 min (scrape interval + rule evaluation + 1 min `for` period) |
| Time to recover after alert | about 1 min |

## Root cause

A manual `kubectl scale` set the deployment to zero replicas. Nothing prevented or flagged the change at the time it was made.

## What went well

- The alert identified the exact deployment through its labels, so no investigation was needed to find the failing service.
- Recovery needed a single command.

## What could be better

- **No notification:** the alert was only visible by looking at Grafana. In a real incident nobody would have been paged.
- **Configuration drift:** the manual change bypassed Ansible, and nothing detected that the live state no longer matched the code in Git.
- **Detection lag:** about two minutes is acceptable for a lab but too slow for a customer-facing API.

## Action items

| Action | Owner | Status |
|---|---|---|
| Route Alertmanager to a real channel (email or chat) | Yusuf Balogun | Open |
| Add an alert on Kong 5xx error rate, so users' experience is measured directly | Yusuf Balogun | Open |
| Evaluate GitOps (for example Argo CD) to detect and revert drift from Git | Yusuf Balogun | Backlog |
| Feed alerts like this into the planned AI ops assistant for plain-language summaries | Yusuf Balogun | Backlog |
