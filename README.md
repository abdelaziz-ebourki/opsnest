# OpsNest

A complete DevOps platform on AWS: a containerized FastAPI service deployed to a
two-node k3s cluster, provisioned with Terraform, configured with Ansible, delivered
by a Jenkins CI/CD pipeline, and monitored with Prometheus, Grafana and Loki.

Developed by a team of five as the final project of the DevOps module,
Master DSBD & IA, Faculté des Sciences Ben M'Sik, Université Hassan II de Casablanca.

## Architecture

```mermaid
flowchart LR
    subgraph AWS["k3s cluster · AWS free tier (2 × t3.micro, Ubuntu 24.04)"]
        direction LR
        subgraph Master["master node"]
            Server["k3s server"]
            Jenkins["Jenkins"]
            Traefik["Traefik"]
            Server --- Jenkins --- Traefik
        end
        subgraph Worker["worker node"]
            Agent["k3s agent"]
            API["OpsNest API"]
            Mon["Prometheus · Grafana · Loki"]
            Agent --- API --- Mon
        end
        Server --- Agent
        Traefik -->|"Ingress"| API
    end

    Dev["Developer"] -->|"git push"| Jenkins
    Jenkins -->|"tests, build"| Img["Docker image"]
    Img -->|"push"| Hub["Docker Hub"]
    Hub -->|"image pull"| AWS
    Jenkins -->|"kubectl deploy / rollout"| AWS
```

- **Cloud:** AWS free tier, 2 × `t3.micro` (Ubuntu 24.04)
- **Orchestration:** k3s (master + worker), chosen over kubeadm for its footprint
- **Delivery:** Jenkins pipeline – lint, test, build, push, deploy
- **Observability:** Prometheus + Grafana (metrics), Loki + Promtail (logs)

## Repository layout

| Path        | Contents                                                     |
| ----------- | ------------------------------------------------------------ |
| `app/`      | FastAPI application (`main.py`), Python dependency manifests |
| `docs/`     | Project documentation (PDF and Typst sources)                |
| `README.md` | Project overview and local setup                             |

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

## Cost control

AWS instances are stopped when the environment is idle, and the whole environment can
be destroyed with `terraform destroy`.
