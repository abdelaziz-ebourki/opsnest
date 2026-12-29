# Kubernetes manifests — OpsNest API

Plain manifests orchestrated with Kustomize (no Helm for the app itself).

## Apply

From the repo root, with a kubeconfig for the cluster (see
`docs/cluster-access.md`):

```bash
kubectl apply -k k8s/
kubectl rollout status deployment/opsnest -n opsnest
kubectl get pods -n opsnest
```

`secret.example.yaml` ships placeholder values only and is applied as-is for
the demo. For a real deployment, replace it out-of-band and never commit the
real Secret:

```bash
kubectl create secret generic opsnest-secrets -n opsnest \
  --from-literal=EXAMPLE_TOKEN='the-real-value' --dry-run=client -o yaml | kubectl apply -f -
```

## Image tags and deploys

`deployment.yaml` references `realabdelaziz/opsnest-api:dev` as a
placeholder. The Jenkins pipeline (`jenkins/Jenkinsfile`) builds and pushes
`realabdelaziz/opsnest-api:<short-sha>`
and its Deploy stage runs
`kubectl set image deployment/opsnest api=realabdelaziz/opsnest-api:<short-sha>`,
so after the first pipeline run the Deployment always points at the exact
tested commit. Pods pull from Docker Hub; the repository is public, so no
image-pull secret is required.

## Objects

| File | Object |
| --- | --- |
| `namespace.yaml` | Namespace `opsnest` |
| `configmap.yaml` | ConfigMap `opsnest-config` (app settings) |
| `secret.example.yaml` | Secret `opsnest-secrets` (example values only) |
| `deployment.yaml` | Deployment `opsnest`, 2 replicas, `/health` probes |
| `service.yaml` | Service `opsnest`, ClusterIP 80 → container 8000 |
| `ingress.yaml` | Ingress `opsnest` (Traefik), path `/` → Service `opsnest` |
| `hpa.yaml` | HorizontalPodAutoscaler `opsnest`, CPU 60%, 2–4 replicas |
