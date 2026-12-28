# Accès au cluster k3s

## Prérequis
- WSL2/Linux avec ansible, ssh et kubectl
- Votre clé publique ajoutée sur le master et le worker (utilisateur `ubuntu`)
- `ansible/inventory/hosts.yml` à jour (IPs et chemin de votre clé)

## Joindre le worker
```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/<VOTRE_CLE>
cd ansible
ansible-playbook site.yml
```

## Récupérer le kubeconfig
```bash
mkdir -p ~/.kube
scp -i ~/.ssh/<VOTRE_CLE> ubuntu@<MASTER_IP>:/etc/rancher/k3s/k3s.yaml ~/.kube/opsnest.yaml
chmod 600 ~/.kube/opsnest.yaml
```

## Accéder à l'API (tunnel SSH)
Le port 6443 n'est pas ouvert dans le security group AWS.
```bash
ssh -i ~/.ssh/<VOTRE_CLE> -f -N -L 6443:127.0.0.1:6443 ubuntu@<MASTER_IP>
export KUBECONFIG=~/.kube/opsnest.yaml
kubectl get nodes
```

## Smoke test
```bash
kubectl create deployment smoke-test --image=nginx:alpine --replicas=2
kubectl rollout status deployment/smoke-test --timeout=90s
kubectl delete deployment smoke-test
```

## Sécurité
Ne jamais versionner la clé privée, le token k3s ni le kubeconfig.
