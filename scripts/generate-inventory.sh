#!/usr/bin/env bash
# Generate ansible/inventory/hosts.yml from Terraform outputs.
set -euo pipefail

export AWS_PROFILE="${AWS_PROFILE:-main-iam-user}"
export AWS_EC2_METADATA_DISABLED=true

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/ansible/inventory"
MASTER_IP="$(terraform -chdir="$ROOT/terraform" output -raw master_public_ip)"
# Worker/monitoring IPs are dynamic and Terraform state goes stale after a
# stop/start, so read the current addresses from AWS by instance ID.
REGION="eu-north-1" # project region pinned by this account's SCP RegionFloor policy
WORKER_IP="$(aws ec2 describe-instances --region "$REGION" --instance-ids "$(terraform -chdir="$ROOT/terraform" output -raw worker_instance_id)" --query 'Reservations[].Instances[].PublicIpAddress' --output text)"
MONITORING_IP="$(aws ec2 describe-instances --region "$REGION" --instance-ids "$(terraform -chdir="$ROOT/terraform" output -raw monitoring_instance_id)" --query 'Reservations[].Instances[].PublicIpAddress' --output text)"

cat > "$ROOT/ansible/inventory/hosts.yml" <<EOF
all:
  children:
    master:
      hosts:
        opsnest-master:
          ansible_host: ${MASTER_IP}
    worker:
      hosts:
        opsnest-worker:
          ansible_host: ${WORKER_IP}
        opsnest-monitoring:
          ansible_host: ${MONITORING_IP}
  vars:
    ansible_user: ubuntu
    ansible_ssh_private_key_file: ~/.ssh/opsnest
    ansible_python_interpreter: /usr/bin/python3
EOF
echo "hosts.yml generated: master=${MASTER_IP} worker=${WORKER_IP} monitoring=${MONITORING_IP}"
