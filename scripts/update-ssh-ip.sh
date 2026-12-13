#!/usr/bin/env bash
# Point the OCI rules for SSH (22) and the Kong proxy (30080) at this machine's current public IP.
set -euo pipefail
SL_ID="${OCI_SECLIST_ID:?Set OCI_SECLIST_ID first}"
MY_IP="$(curl -s ifconfig.me)/32"
RULES=$(oci network security-list get --security-list-id "$SL_ID" \
  --query 'data."ingress-security-rules"' --raw-output)
NEW_RULES=$(echo "$RULES" | jq --arg ip "$MY_IP" \
  'map(if .protocol == "6" and ((.["tcp-options"]["destination-port-range"].min // 0) as $p | ($p == 22 or $p == 30080 or $p == 30300))
       then .source = $ip else . end)')
oci network security-list update --security-list-id "$SL_ID" \
  --ingress-security-rules "$NEW_RULES" --force > /dev/null
echo "SSH, Kong and Grafana rules now allow $MY_IP"
