# Accessing the k3s cluster

## Prerequisites
- WSL2/Linux with ansible, ssh and kubectl
- Your public key added on the master and the worker (`ubuntu` user)
- `ansible/inventory/hosts.yml` up to date (IPs and your key path)

## Join the worker
```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/<YOUR_KEY>
cd ansible
ansible-playbook site.yml
```

## Retrieve the kubeconfig
```bash
mkdir -p ~/.kube
scp -i ~/.ssh/<YOUR_KEY> ubuntu@<MASTER_IP>:/etc/rancher/k3s/k3s.yaml ~/.kube/opsnest.yaml
chmod 600 ~/.kube/opsnest.yaml
```

## Access the API (SSH tunnel)
Port 6443 is not open in the AWS security group.
```bash
ssh -i ~/.ssh/<YOUR_KEY> -f -N -L 6443:127.0.0.1:6443 ubuntu@<MASTER_IP>
export KUBECONFIG=~/.kube/opsnest.yaml
kubectl get nodes
```

## Smoke test
```bash
kubectl create deployment smoke-test --image=nginx:alpine --replicas=2
kubectl rollout status deployment/smoke-test --timeout=90s
kubectl delete deployment smoke-test
```

## Security
Never commit the private key, the k3s token, or the kubeconfig.
