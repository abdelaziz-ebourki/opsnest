#!/usr/bin/env bash
# Génère ansible/inventory/hosts.yml à partir des sorties Terraform.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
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
    ansible_ssh_private_key_file: ~/.ssh/opsnest-key
    ansible_python_interpreter: /usr/bin/python3
EOF
echo "hosts.yml généré : master=${MASTER_IP} worker=${WORKER_IP}"
