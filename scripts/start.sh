#!/usr/bin/env bash
# Start the OpsNest master, worker and monitoring instances and print their (new) public IPs.
set -euo pipefail

export AWS_PROFILE="${AWS_PROFILE:-main-iam-user}"
export AWS_EC2_METADATA_DISABLED=true

REGION="eu-north-1" # project region pinned by this account's SCP RegionFloor policy
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/../terraform"

MASTER_ID="$(terraform output -raw master_instance_id)"
WORKER_ID="$(terraform output -raw worker_instance_id)"
MONITORING_ID="$(terraform output -raw monitoring_instance_id)"

aws ec2 start-instances --region "$REGION" --instance-ids "$MASTER_ID" "$WORKER_ID" "$MONITORING_ID" >/dev/null
aws ec2 wait instance-running --region "$REGION" --instance-ids "$MASTER_ID" "$WORKER_ID" "$MONITORING_ID"

echo "Instances running (public IPs change on every start):"
aws ec2 describe-instances --region "$REGION" --instance-ids "$MASTER_ID" "$WORKER_ID" "$MONITORING_ID" \
  --query 'Reservations[].Instances[].{name:Tags[?Key==`Name`]|[0].Value,state:State.Name,public_ip:PublicIpAddress}' \
  --output table
