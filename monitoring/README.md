# Monitoring (kube-prometheus-stack)

Prometheus, Alertmanager, Grafana, the Prometheus operator,
kube-state-metrics, and node-exporter (DaemonSet), installed from the
`prometheus-community/kube-prometheus-stack` chart with the values in
[`kube-prometheus-values.yaml`](kube-prometheus-values.yaml).

## Scheduling

The cluster has a dedicated monitoring node (label
`opsnest.io/role=monitoring`, taint `opsnest.io/monitoring=true:NoSchedule`).
Prometheus, Alertmanager, Grafana, the operator, and kube-state-metrics pin
to it via `nodeSelector` + tolerations and run nowhere else; node-exporter
runs on every node. The master keeps only the control plane, Jenkins, and
Traefik, and the worker keeps the app replicas.

## Access

From your workstation (cluster tunnel on 6443 up, see
[`docs/cluster-access.md`](../docs/cluster-access.md)):

```bash
export KUBECONFIG=~/.kube/opsnest.yaml

# Grafana
kubectl port-forward -n prometheus svc/kube-prometheus-stack-grafana 3000:80
# -> http://localhost:3000 (admin user; password below)

# Prometheus UI
kubectl port-forward -n prometheus svc/kube-prometheus-stack-prometheus 9090:9090
# -> http://localhost:9090/graph
```

The Grafana admin password is injected at install time from the
`kube-prometheus-stack-grafana` Secret (key `admin-password`) and is never
committed to Git. Authorized operators can retrieve it with:

```bash
kubectl get secret kube-prometheus-stack-grafana -n prometheus \
  -o jsonpath='{.data.admin-password}' | base64 -d; echo
```

Treat the output as a secret: don’t paste it into chats, tickets, or logs.

## Retention and resources

Sized for small `t3.small` nodes:

- Prometheus: **2-day retention** on a **1Gi** local-path PVC (on the
  monitoring node), 512Mi request / 1Gi limit.
- Alertmanager: 48h retention, 128Mi/256Mi.
- Grafana: 256Mi/512Mi, ephemeral dashboard DB (dashboards are provisioned
  from ConfigMaps by the sidecar, so they survive pod restarts).

Defaults (10-day Prometheus retention, unbounded disks) do not fit two
6.8G root volumes and must not be reintroduced casually.

## Changing the Grafana admin password

```bash
read -s NEW_PW; echo
B64=$(printf '%s' "$NEW_PW" | base64 -w0); unset NEW_PW
kubectl patch secret kube-prometheus-stack-grafana -n prometheus --type merge \
  -p "{\"data\":{\"admin-password\":\"$B64\"}}"
kubectl rollout restart deployment/kube-prometheus-stack-grafana -n prometheus
kubectl rollout status deployment/kube-prometheus-stack-grafana -n prometheus
```

## Install notes (why this stack was completed manually)

The Helm install repeatedly wedged the master apiserver (the 2GB control
plane saturates under Helm’s server-side-apply storm over the ~127 rendered
objects, even with `--disable-openapi-validation`). The 10 monitoring CRDs
were applied first with `kubectl --validate=false`, then the remaining
rendered objects were applied sequentially from `helm template` output with
`--field-manager helm` and `--validate=false` (skipping only the admission
webhook configurations and certgen hook jobs), so a later
`helm upgrade --install` with the same values can adopt them and add the
webhooks. If the API wedges again, restarting only the k3s
service on the master (`sudo systemctl restart k3s` — Jenkins’ Docker
container is unaffected) resets the apiserver’s ballooned in-memory caches.

Verify targets after install:

```bash
kubectl port-forward -n prometheus svc/kube-prometheus-stack-prometheus 9090:9090 &
curl -s 'http://localhost:9090/api/v1/query?query=up' | head -c 400; echo
kill %1
```
