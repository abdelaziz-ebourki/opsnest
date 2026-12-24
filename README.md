# OpsNest

A complete DevOps platform on AWS: a containerized FastAPI service deployed to a
two-node k3s cluster, provisioned with Terraform, configured with Ansible, delivered
by a Jenkins CI/CD pipeline, and monitored with Prometheus, Grafana and Loki.

Developed by a team of five as the final project of the DevOps module,
Master DSBD & IA, Faculté des Sciences Ben M'Sik, Université Hassan II de Casablanca.

> **Status:** planning phase – the backlog and project plan are ready;
> implementation starts with Sprint 1.

## What this repository contains

| Area          | What lives here                                                    |
| ------------- | ------------------------------------------------------------------ |
| `app/`        | FastAPI application, pytest suite, multi-stage Dockerfile          |
| `terraform/`  | AWS infrastructure: 2 EC2 instances, security group, key pair      |
| `ansible/`    | Inventory and roles to configure nodes and install k3s             |
| `k8s/`        | Kubernetes manifests: namespace, Deployment, Service, Ingress, HPA |
| `jenkins/`    | `Jenkinsfile` (build, test, image, deploy) and deploy script       |
| `monitoring/` | Helm values for kube-prometheus-stack and Loki                     |
| `docs/`       | Project plan, architecture diagram, report, screenshots            |

## Architecture

```
Developer ──git push──► Jenkins ──► tests ──► Docker image ──► Docker Hub
                                                                  │
                                                                  ▼
AWS (free tier)                          kubectl deploy / rollout
├── master node  (t3.micro)   k3s server · Jenkins · Traefik
└── worker node  (t3.micro)   k3s agent · OpsNest API · monitoring
```

- **Cloud:** AWS free tier, 2 × `t3.micro` (Ubuntu 24.04)
- **Orchestration:** k3s (master + worker), chosen over kubeadm for its footprint
- **Delivery:** Jenkins pipeline – lint, test, build, push, deploy
- **Observability:** Prometheus + Grafana (metrics), Loki + Promtail (logs)

## Project management

The work is managed as a Scrum project in Jira (key `OPSN`): 7 epics, 27 user stories,
89 story points over 3 sprints (19–29 December 2026, submission on 30 December).

Team roles (5 members):

- **M1** – Scrum Master: Jira hygiene, coaching, ceremonies (no coding, no documentation)
- **M2** – Product Owner _and_ developer: backlog priority + Terraform, dashboard, report
- **M3** – Developer: Ansible, k3s, Prometheus stack, reproduction guide
- **M4** – Developer: Jenkins, pipeline, registry, rebuild test
- **M5** – Developer: FastAPI, Docker, Kubernetes manifests, Loki

## Documentation

- [`docs/opsnest-project-plan.pdf`](docs/opsnest-project-plan.pdf) – full project plan:
  context, architecture, team organization, Scrum process, work breakdown
  (epics → stories → tasks → sub-tasks), Jira configuration, delivery plan and risks.
- [`docs/opsnest-project-plan.typ`](docs/opsnest-project-plan.typ) – Typst source of the plan.
- [`docs/project-brief.pdf`](docs/project-brief.pdf) – the assignment statement.

## Getting started

### Run the API locally

Requires Python 3.12+.

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r app/requirements-dev.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Then check:

- `curl http://127.0.0.1:8000/health` → `{"status":"ok"}`
- `http://127.0.0.1:8000/docs` → OpenAPI (Swagger UI)

### Deploy the platform

The platform is not deployed yet. Setup instructions (Terraform → Ansible → Jenkins →
Kubernetes → monitoring) will be added to this README as each epic is delivered, and
will be validated by a full destroy-and-recreate test before the final submission.

## Cost notice

The AWS resources are stopped when the team is not working on the project, and the
whole environment can be destroyed with `terraform destroy`. See the plan for details.
