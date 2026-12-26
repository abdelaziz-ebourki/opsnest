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
| `app/`       | FastAPI application (`main.py`), Python dependency manifests |
| `terraform/` | AWS infrastructure skeleton (versions, provider, variables)  |
| `docs/`      | Project documentation (PDF and Typst sources)                |
| `README.md`  | Project overview and local setup                             |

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

### API endpoints

Items are stored in memory (no database) with auto-incrementing integer IDs.

| Method | Endpoint | Purpose |
| ------ | -------- | ------- |
| `GET` | `/health` | Liveness/readiness probe used by Kubernetes |
| `GET` | `/items` | List all items |
| `POST` | `/items` | Create an item (`{"name": "...", "description": "..."}`), returns `201` |
| `GET` | `/items/{id}` | Read one item, `404` when unknown |
| `PUT` | `/items/{id}` | Replace an item, `404` when unknown |
| `PATCH` | `/items/{id}` | Partially update an item, `404` when unknown |
| `DELETE` | `/items/{id}` | Delete an item, returns `204`, `404` when unknown |

### Run the tests

```bash
pytest --cov=app
```

### Manual smoke test with curl

With the server running (`uvicorn app.main:app --reload --host 0.0.0.0 --port 8000`):

```bash
curl -i http://127.0.0.1:8000/health
curl -i -X POST http://127.0.0.1:8000/items \
  -H 'Content-Type: application/json' \
  -d '{"name":"gateway","description":"Edge proxy"}'
curl -i -X POST http://127.0.0.1:8000/items \
  -H 'Content-Type: application/json' -d '{"name":""}'
curl -i http://127.0.0.1:8000/items
curl -i http://127.0.0.1:8000/items/1
curl -i http://127.0.0.1:8000/items/999
```

Expected: `201` on the valid POST, `422` on the empty name, `200` on the list and
existing item, `404 {"detail":"Item not found"}` on `/items/999`.

### Validate the Terraform skeleton

Requires Terraform 1.9+.

```bash
cd terraform
terraform init
terraform validate
terraform plan
```

With no resources declared yet, `plan` reports `No changes`. Region, instance type and
key name are variables with defaults in `variables.tf` (`eu-west-3`, `t3.micro`,
`opsnest-key`); override them with `-var="aws_region=..."` or a local, gitignored
`terraform.tfvars`. State files, plans and the `.terraform/` directory are gitignored
(the provider lock file `.terraform.lock.hcl` is committed) — run `terraform plan`
before every `apply`.

## Cost control

AWS instances are stopped when the environment is idle, and the whole environment can
be destroyed with `terraform destroy`.

## Images Docker

Le `Dockerfile` construit l'image de l'API. Chaque image est taguée avec le hash court du commit Git, au format `opsnest/api:<short-sha>`.

Exemple : `opsnest/api:b3f7bac`

Le hash est celui de `git rev-parse --short HEAD`, donc une image correspond toujours à un commit précis.

### Construire et lancer une image

```bash
docker build -t opsnest/api:$(git rev-parse --short HEAD) .
docker run --rm -p 8000:8000 opsnest/api:$(git rev-parse --short HEAD)
```

Le tag `opsnest/api:dev` est réservé au développement local, avec `docker compose up --build`.