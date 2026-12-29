# OpsNest

A complete DevOps platform on AWS: a containerized FastAPI service deployed to a
two-node k3s cluster, provisioned with Terraform, configured with Ansible, delivered
by a Jenkins CI/CD pipeline, and monitored with Prometheus, Grafana and Loki.

![Pipeline](docs/build-badge.svg)
Last verified full pipeline run: build #7 SUCCESS in 1m51s on commit `2682cd8` — see [docs/ci-cd.md](docs/ci-cd.md).

Developed by a team of five as the final project of the DevOps module,
Master DSBD & IA, Faculté des Sciences Ben M'Sik, Université Hassan II de Casablanca.

## Architecture

```mermaid
flowchart LR
    subgraph AWS["k3s cluster · AWS free tier (2 × t3.small, Ubuntu 24.04)"]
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
| `terraform/` | AWS infrastructure (S3 state backend, key pair, SG, EC2)    |
| `scripts/`   | EC2 start/stop helper scripts (bash; WSL2/Git Bash on Windows) |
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

### Provision the Terraform infrastructure

Requires Terraform 1.9+ and AWS credentials configured locally (never committed), e.g.
`export AWS_PROFILE=main-iam-user`.

```bash
cd terraform
terraform init
terraform validate
terraform plan -out=instance.tfplan
terraform apply instance.tfplan
terraform output
```

This creates an EC2 key pair from the local public key (`~/.ssh/opsnest.pub`, the
private key never leaves the workstation), a security group (SSH `22` open to any
source but key-only authentication — password auth is disabled on the images, the
passphrase-protected shared key lives in the team password vault, and `fail2ban`/sshd
hardening is applied by the Ansible base role; `80`/`443` public, all other ports
internal between the nodes), and two Ubuntu 24.04 `t3.micro` instances tagged
`Project=OpsNest`, `Role=master|worker`. Region, instance type and key name are
variables with defaults in `variables.tf` (`eu-north-1` — the project region assigned
to this account — `t3.micro`, `opsnest-key`). State is stored in a shared, versioned,
encrypted S3 backend with locking (`backend.tf`); plan files, local state and the
`.terraform/` directory are gitignored (the provider lock file is committed) — always
run `terraform plan` before `apply`.

Verify SSH access to both nodes:

```bash
ssh -i ~/.ssh/opsnest ubuntu@$(terraform output -raw master_public_ip)
ssh -i ~/.ssh/opsnest ubuntu@$(terraform output -raw worker_public_ip)
```

After every start, regenerate the (gitignored) Ansible inventory from Terraform
outputs — public IPs change on stop/start, except the master's Elastic IP stable
address once allocated:

```bash
./scripts/generate-inventory.sh   # writes ansible/inventory/hosts.yml
```

## Accessing the deployed application

The API is exposed through the k3s Traefik ingress (`k8s/ingress.yaml`) on
the master's public IP — a stable Elastic IP once allocated:

```bash
MASTER_IP=$(terraform -chdir=terraform output -raw master_public_ip)
curl http://$MASTER_IP/health   # {"status":"ok"}
curl http://$MASTER_IP/docs     # Swagger UI (same URLs work in a browser)
```

Apply the ingress on its own (`kubectl apply -f k8s/ingress.yaml`); re-running
`kubectl apply -k k8s/` would reset the Deployment image to the manifest
placeholder — see the caution in [docs/ci-cd.md](docs/ci-cd.md).

## Cost control

### Budget alarm

A monthly AWS Budget `opsnest-monthly` (USD 10, COST) emails the account owner at
80% of actual spend and 100% of forecasted spend. Recreate it with:

```bash
export AWS_PROFILE=main-iam-user AWS_DEFAULT_REGION=us-east-1
aws budgets create-budget --account-id <account-id> \
  --budget '{"BudgetName":"opsnest-monthly","BudgetLimit":{"Amount":"10","Unit":"USD"},"TimeUnit":"MONTHLY","BudgetType":"COST"}' \
  --notifications-with-subscribers '[{"Notification":{"NotificationType":"ACTUAL","ComparisonOperator":"GREATER_THAN","Threshold":80},"Subscribers":[{"SubscriptionType":"EMAIL","Address":"<your-email>"}]},{"Notification":{"NotificationType":"FORECASTED","ComparisonOperator":"GREATER_THAN","Threshold":100},"Subscribers":[{"SubscriptionType":"EMAIL","Address":"<your-email>"}]}]'
```

Console equivalent: Billing → Budgets → Create budget → USD 10 monthly cost budget with
the same email alerts. Check spend any time with
`aws budgets describe-budgets --account-id <account-id>`.

### Start/stop scripts

Instances are stopped when the environment is idle — two `t3.micro` running 24/7 would
burn through the account credits; stopped instances only bill their EBS volumes.

```bash
./scripts/stop.sh   # stop master + worker, wait until stopped
./scripts/start.sh  # start both, wait until running, print the new public IPs
```

The scripts resolve instance IDs from Terraform outputs (`AWS_PROFILE` defaults to
`main-iam-user`, region `eu-north-1`). On Windows, run them under WSL2 or Git Bash, or
use the raw commands:

```bash
aws ec2 stop-instances --region eu-north-1 --instance-ids <master-id> <worker-id>
aws ec2 start-instances --region eu-north-1 --instance-ids <master-id> <worker-id>
```

Public IPs change on every start — re-read them with `terraform output` (after a
refresh) or `aws ec2 describe-instances`. Stop/start is idempotent: stopping stopped
instances is a no-op.

### Teardown rehearsal (`terraform destroy`)

Destroying deletes the instances **and their disks** — there is no data on them yet by
design (in-memory app store), and the S3 state bucket survives a destroy. The full
cycle was rehearsed once: `terraform plan -destroy -out=destroy.tfplan` (review: 4 to
destroy) → `terraform apply destroy.tfplan` → `terraform plan -out=instance.tfplan` →
`terraform apply instance.tfplan` → `./scripts/stop.sh`. Terminated instances linger in
`describe-instances` output (state `terminated`) for about an hour; recreated instances
get new IDs, security group and public IPs.

## Docker images

The `Dockerfile` builds the API image. Each image is tagged with the short Git commit hash, in the format `opsnest/api:<short-sha>`.

Example: `opsnest/api:b3f7bac`

The hash is that of `git rev-parse --short HEAD`, so an image always corresponds to a precise commit.

### Build and run an image

```bash
docker build -t opsnest/api:$(git rev-parse --short HEAD) .
docker run --rm -p 8000:8000 opsnest/api:$(git rev-parse --short HEAD)
```

The `opsnest/api:dev` tag is reserved for local development, with `docker compose up --build`.