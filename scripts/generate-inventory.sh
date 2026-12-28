#!/usr/bin/env bash
# Génère ansible/inventory/hosts.yml à partir des sorties Terraform.
set -euo pipefail

export AWS_PROFILE="${AWS_PROFILE:-main-iam-user}"
export AWS_EC2_METADATA_DISABLED=true

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/ansible/inventory"
MASTER_IP="$(terraform -chdir="$ROOT/terraform" output -raw master_public_ip)"
WORKER_IP="$(terraform -chdir="$ROOT/terraform" output -raw worker_public_ip)"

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
  vars:
    ansible_user: ubuntu
    ansible_ssh_private_key_file: ~/.ssh/opsnest
    ansible_python_interpreter: /usr/bin/python3
EOF
echo "hosts.yml généré : master=${MASTER_IP} worker=${WORKER_IP}"
