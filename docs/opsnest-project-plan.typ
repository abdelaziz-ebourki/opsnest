// ============================================================
//  OpsNest – Project Plan, Work Breakdown & Scrum Guide
//  Master DSBD & IA – DevOps module
// ============================================================

#set page(paper: "a4", margin: (x: 2.1cm, y: 2.3cm), numbering: "1")
#set text(size: 10.5pt, lang: "en")
#set par(justify: true, leading: 0.68em)
#set heading(numbering: "1.1")
#show heading: set text(fill: rgb("#123B5C"))
#show heading: set block(above: 14pt, below: 7pt)

#let accent = rgb("#1F4E79")
#let light = rgb("#EAF1F8")
#let subtle = luma(246)
#let ok = rgb("#2E7D32")
#let warn = rgb("#B45309")

// ---------- helpers ----------

#let callout(body, fill: light, border: accent) = block(
  width: 100%,
  fill: fill,
  stroke: (left: 2.5pt + border),
  inset: (x: 9pt, y: 7pt),
  radius: 2pt,
  above: 0.7em,
  below: 0.9em,
)[#body]

#let tbl(columns, ..cells) = table(
  columns: columns,
  stroke: 0.5pt + luma(175),
  inset: (x: 5pt, y: 4.5pt),
  fill: (x, y) => if y == 0 { light } else { white },
  ..cells,
)

#let story(id, title, meta, body) = block(
  breakable: false,
  width: 100%,
  below: 0.9em,
)[
  #block(fill: accent, inset: (x: 8pt, y: 4pt))[
    #text(fill: white, weight: "bold", size: 9.5pt)[#id · #title]
    #h(1fr)
    #text(fill: white, size: 8.5pt)[#meta]
  ]
  #block(stroke: 0.5pt + luma(165), inset: (x: 8pt, y: 6pt))[#body]
]

// ============================================================
//  COVER
// ============================================================

#align(center)[
  #v(2.2cm)
  #text(size: 32pt, weight: "bold", fill: accent)[OpsNest] \
  #v(6pt)
  #text(size: 14pt)[DevOps Platform on AWS] \
  #v(2pt)
  #text(size: 11.5pt, fill: luma(90))[Project plan · Work breakdown · Scrum guide] \
  #v(1.5cm)
  #line(length: 55%, stroke: 1pt + accent)
  #v(1.1cm)
  #text(size: 10.5pt)[
    Master DSBD & IA --- DevOps module \
    Faculté des Sciences Ben M'Sik \
    Université Hassan II de Casablanca
  ] \
  #v(9mm)
  #text(size: 10pt, fill: luma(80))[Team of 5 · Version 1.0 · December 2026]
]

#pagebreak()

// ============================================================
//  CONTENTS
// ============================================================

#outline(title: [Contents], depth: 2)

#pagebreak()

// ============================================================
// 1. EXECUTIVE SUMMARY
// ============================================================

= Executive summary

*OpsNest* is a complete DevOps platform built on AWS free-tier resources. A small
containerized REST API is provisioned, configured, delivered and monitored with the
full tool chain required by the project brief:

#callout[
  *The one-line pitch:* a developer pushes to Git, and a Jenkins pipeline tests the
  code, builds a Docker image, and deploys it to a two-node Kubernetes cluster that was
  created with Terraform and configured with Ansible --- then Grafana shows it running.
]

The application itself is deliberately simple (a FastAPI service with three business
endpoints). The engineering value lies in the *platform* around it:

- *Infrastructure as code* --- two EC2 virtual machines on AWS, provisioned by Terraform.
- *Configuration management* --- nodes prepared and a k3s cluster installed by Ansible.
- *Containerization* --- the API packaged as a Docker image.
- *CI/CD* --- a Jenkins pipeline: checkout, lint, test, build, push, deploy.
- *Orchestration* --- Kubernetes Deployment, Service, Ingress, probes and scaling.
- *Observability* --- Prometheus, Grafana and Loki for metrics and logs.
- *Agile delivery* --- a Scrum backlog managed in Jira by a team of five.

The work is decomposed into *7 epics, 27 user stories and 89 story points*, delivered
over three sprints between 19 and 29 December 2026, with the deadline of
*30 December 2026* as the submission buffer.

// ============================================================
// 2. CONTEXT AND OBJECTIVES
// ============================================================

= Context and objectives

== Academic context

This project is the final assignment of the DevOps module (Master DSBD & IA, FSB M,
Université Hassan II de Casablanca). It is carried out by a team of five students and
must be delivered --- report, presentation and reproducible infrastructure --- before
*30 December 2026*.

The same team also has a management project based on Jira and Scrum. OpsNest is used
as the *single subject for both courses*: the DevOps work is the product, and the Jira
board is how the work is organized. This document is the bridge between the two.

== Requirements mapping

#tbl(
  (1fr, 1fr),
  [*Requirement (brief)*], [*How OpsNest covers it*],
  [Containerized application + Dockerfile], [E1 --- FastAPI API, multi-stage Dockerfile],
  [Automated CI/CD chain], [E4 --- Jenkins pipeline with tests, build, push and deploy],
  [Kubernetes cluster, master + worker], [E3 --- k3s server on master, agent on worker],
  [Terraform provisioning], [E2 --- 2 EC2 instances, security group, key pair, outputs],
  [Ansible configuration], [E3 --- base role, k3s server role, k3s agent role],
  [Kubernetes manifests], [E5 --- namespace, Deployment, Service, Ingress, probes],
  [Monitoring (optional)], [E6 --- kube-prometheus-stack, app metrics, Loki],
  [Documentation to reproduce], [E7 --- README, architecture diagram, report, slides],
)

== Scope

*In scope:* one API, one cluster, one shared AWS environment, one Jenkins instance,
monitoring, documentation and a 10-minute demo.

*Out of scope:* microservices, databases, high availability, multi-region, paid cloud
services, production-grade security hardening. These are deliberately excluded to keep
the twelve available days focused on the graded infrastructure work.

#callout(fill: luma(244), border: warn)[
  *Scope rule:* after Sprint 2 the scope is frozen. Only hardening, monitoring and
  documentation may be added --- and the two "stretch" stories can be dropped without
  endangering the delivery.
]

// ============================================================
// 3. PRODUCT DEFINITION
// ============================================================

= Product definition

== The OpsNest API

A small FastAPI service with an in-memory store (no database --- it would add risk
without adding graded value).

#tbl(
  (auto, auto, 1fr),
  [*Method*], [*Endpoint*], [*Purpose*],
  [`GET`], [`/health`], [Liveness/readiness probe used by Kubernetes],
  [`GET`], [`/items`], [List all items],
  [`POST`], [`/items`], [Create an item (validated payload)],
  [`GET`], [`/items/{id}`], [Read one item, `404` when unknown],
  [`GET`], [`/metrics`], [Prometheus metrics (added in E6)],
  [`GET`], [`/docs`], [OpenAPI documentation, generated automatically],
)

== Platform architecture

*Delivery chain (every change follows this path):*

#tbl(
  (auto, auto, auto, auto, auto, auto, auto),
  [*git push*], [→], [*Jenkins*], [→], [*Docker Hub*], [→], [*k3s cluster*],
)

*Runtime layers:*

#tbl(
  (auto, 1fr),
  [*Layer*], [*What runs there*],
  [Workstation], [git, Terraform, Ansible, kubectl, Typst (this document)],
  [AWS account], [2 × EC2 `t3.micro` (master + worker), security group, SSH key pair],
  [Master node], [k3s server, Jenkins (Docker container), Traefik ingress],
  [Worker node], [k3s agent, OpsNest API pods, monitoring stack],
  [External services], [Docker Hub (image registry), Jira (backlog), GitHub/GitLab (code)],
)

The request path in production is: *Traefik Ingress → Service → OpsNest pods*, and the
metrics path is *Prometheus → Grafana*.

== Technology stack

#tbl(
  (auto, auto, 1fr),
  [*Layer*], [*Technology*], [*Why this choice*],
  [Cloud], [AWS, 2 × t3.micro], [750 free hours per month, recommended in the brief],
  [Orchestration], [k3s], [Fits in 1 GB RAM; real master/worker topology],
  [IaC], [Terraform], [Required; declarative VM and network provisioning],
  [Configuration], [Ansible], [Required; idempotent node setup and k3s roles],
  [CI/CD], [Jenkins], [Recommended by the professor; pipeline as code],
  [Registry], [Docker Hub], [Free, simple authentication from Jenkins],
  [Application], [Python 3.12 + FastAPI], [Team's shared language; concise API code],
  [Tests], [pytest + coverage], [Fast, standard, easy in the pipeline],
  [Monitoring], [Prometheus, Grafana, Loki], [Rubric's own suggestion; Helm charts],
  [Management], [Jira (Scrum)], [Required by the parallel management course],
)

#callout[
  *k3s instead of kubeadm:* a `t3.micro` instance has 1 GB of RAM. The kubeadm control
  plane needs about 2 GB, while k3s runs comfortably on 1 GB. The brief explicitly
  allows Minikube, k3s or kubeadm --- k3s keeps the master/worker model at a fraction
  of the cost.
]

== Repository layout

The project is a monorepo named *opsnest*:

#block(fill: subtle, inset: 10pt, radius: 3pt, width: 100%)[
  ```text
  opsnest/
  ├── app/            FastAPI application, tests, Dockerfile, compose file
  ├── terraform/      AWS VMs, security group, key pair, outputs
  ├── ansible/        inventory + roles (common, k3s-master, k3s-worker)
  ├── k8s/            namespace, deployment, service, ingress, hpa
  ├── jenkins/        Jenkinsfile and deploy script
  ├── monitoring/     Helm values for kube-prometheus-stack and Loki
  ├── docs/           this plan, architecture diagram, report, screenshots
  └── README.md       reproduction guide
  ```
]

== Security and cost guardrails

- SSH (port 22) restricted to the team's public IP; application ports (80/443) public;
  Kubernetes and Jenkins ports *internal only* (Jenkins accessed through an SSH tunnel).
- No secret in Git: Docker Hub token and kubeconfig are stored in Jenkins credentials.
- Container runs as a non-root user.
- AWS: budget alarm, instances stopped when idle, and `terraform destroy` documented
  and rehearsed. Two instances running 24/7 exceed the 750 free hours --- this is a
  real cost risk, mitigated by discipline (see section 9).

// ============================================================
// 4. TEAM ORGANIZATION
// ============================================================

= Team organization

Five people, twelve days. The single biggest risk is coordination overhead, so every
area has *exactly one owner* and every change goes through a reviewed pull request.

== Roles

#tbl(
  (auto, 1fr, auto, auto),
  [*Member*], [*Role*], [*Owns*], [*Epics*],
  [*M1*], [Scrum Master --- Jira hygiene, coaching, ceremony facilitation, sprint
  reports. *No coding, no documentation*], [Process], [--],
  [*M2*], [Product Owner *and* developer --- backlog priority, stakeholder contact,
  plus Terraform and the Grafana dashboard], [Infrastructure + PO], [E2, part of E6/E7],
  [*M3*], [Developer --- Ansible, k3s, Prometheus stack, reproduction guide],
  [Cluster + monitoring], [E3, E6],
  [*M4*], [Developer --- Jenkins, pipeline, registry, rebuild test], [Delivery], [E4],
  [*M5*], [Developer --- FastAPI, Docker, Kubernetes manifests, Loki],
  [App + k8s], [E1, E5],
)

The professor (or supervisor) is the external stakeholder: they attend the sprint
reviews and validate priorities. The *Product Owner is one of the five members* and
wears two hats --- backlog management and development --- so there is no dedicated
manager. The *Scrum Master is a coach, not a delivery owner*: they do not code, do not
write documentation, and do not order the backlog.

== Ownership, pairing and handoffs

- *One owner per area*, but every pull request needs *one reviewer* --- nobody merges
  their own work unreviewed.
- *Handoff 1 (Sprint 1 end):* M2 (Terraform) → M3 (Ansible). The VMs, IPs and key pair
  are the interface: documented in the `terraform` outputs and the README.
- *Handoff 2 (Sprint 2):* M5 (manifests + image) → M4 (deploy stage). The interface is
  the image name/tag and the kubeconfig.
- *Pairing:* M2 pairs with M3 on the first k3s install; M2 pairs with M5 on the Grafana
  dashboard. Pairing is planned in the sprint backlog, not improvised.
- *Documentation* is distributed: each story owner documents their own area, and M2
  (as PO) consolidates the final report and slides. The Scrum Master does not write
  documentation --- their output is the Jira board, the sprint reports and the
  retrospective notes.

== Capacity and communication

- Assumption: each member can invest *15–20 hours per sprint* (the team also has
  another project). Initial velocity assumption: *30–33 story points per sprint*,
  recalculated after Sprint 1. The PO (M2) carries roughly 20% management overhead
  on top of development; the Scrum Master's effort is facilitation and Jira hygiene,
  outside the pointed backlog.
- *Daily scrum:* 15 minutes, same time every day, on the team chat/video.
- *Asynchronous:* Jira is the single source of truth --- "no ticket, no work".
- *Weekly review* with the supervisor; sprint reviews at the end of each sprint.

// ============================================================
// 5. SCRUM PROCESS
// ============================================================

= Scrum process

== Sprint model

#tbl(
  (auto, auto, 1fr),
  [*Phase*], [*Dates (2026)*], [*Goal*],
  [Sprint 0], [Fri 18 Dec], [Setup: Jira project, repo, backlog, architecture draft],
  [Sprint 1], [Sat 19 -- Tue 22 Dec], [AWS VMs + k3s master + containerized app],
  [Sprint 2], [Wed 23 -- Sat 26 Dec], [Two-node cluster + Jenkins deploying end-to-end],
  [Sprint 3], [Sun 27 -- Tue 29 Dec], [Monitoring, reproducibility, report and slides],
  [Buffer], [Wed 30 Dec], [Fixes, packaging, submission before midnight],
)

== Ceremonies

#tbl(
  (auto, auto, auto, 1fr),
  [*Event*], [*When*], [*Duration*], [*Output*],
  [Sprint planning], [Start of each sprint], [60 min],
  [Sprint goal, selected stories, task breakdown, owner per story],
  [Daily scrum], [Every day], [15 min], [What I did / what I do / blockers],
  [Backlog refinement], [Mid-sprint], [30 min], [Next stories are Ready (see 5.3)],
  [Sprint review], [End of sprint], [30 min], [Demo of the increment, stakeholder feedback],
  [Retrospective], [End of sprint], [20 min], [Two improvements carried into the next sprint],
)

== Definitions of Ready and Done

*Definition of Ready (a story can enter a sprint only if):*

- It has a clear value statement and testable acceptance criteria.
- Dependencies are identified and unblocked.
- It is estimated at 8 points or fewer.
- It can be demonstrated on the shared environment.
- An owner is assigned.

*Definition of Done (a story is Done only if):*

- Code/config is merged into `main` through a reviewed pull request.
- The Jenkins pipeline is green (where applicable).
- Acceptance criteria were demonstrated on the shared AWS environment.
- The README section for that area is updated.
- The Jira issue is moved to *Done* with evidence (screenshot or log link).

== Estimation

Planning poker with the Fibonacci scale: *1, 2, 3, 5, 8, 13*. US-01 (the API
skeleton) is the reference story at 3 points. Points measure relative size, not hours;
velocity from the first sprint replaces the initial assumption.

// ============================================================
// 6. WORK BREAKDOWN STRUCTURE
// ============================================================

= Work breakdown structure

== Hierarchy and conventions

Work is represented in Jira with four levels:

#tbl(
  (auto, 1fr, 1fr),
  [*Level*], [*Jira issue type*], [*Meaning and example*],
  [1], [*Epic*], [A large theme: `E4 – CI/CD`],
  [2], [*Story*], [A deliverable value: `OPSN-15 Pipeline deploys the app`],
  [3], [*Task*], [A unit of work inside a story: `Add build & push stage`],
  [4], [*Sub-task*], [The smallest tracked step: `Store kubeconfig as a secret file`],
)

Additional issue types: *Bug* (defect found during a demo) and *Spike* (time-boxed
investigation --- used only if k3s installation blocks us for more than half a day).

== Backlog overview

#tbl(
  (auto, 1fr, auto, auto, auto),
  [*Epic*], [*Scope*], [*Stories*], [*Points*], [*Sprint(s)*],
  [*E1*], [Application and containerization], [4], [12], [S1],
  [*E2*], [Cloud infrastructure with Terraform], [3], [10], [S1--S2],
  [*E3*], [Node configuration and k3s cluster], [4], [13], [S1--S2],
  [*E4*], [CI/CD with Jenkins], [5], [18], [S2--S3],
  [*E5*], [Kubernetes deployment], [4], [10], [S2--S3],
  [*E6*], [Monitoring and observability], [3], [13], [S3],
  [*E7*], [Documentation and delivery], [4], [13], [S1--S3],
  [*Total*], [7 epics], [27], [89], [3 sprints],
)

Sprint load: *Sprint 1 = 33 pts*, *Sprint 2 = 27 pts*, *Sprint 3 = 29 pts*
(stretch stories included --- see section 8).

== Epic E1 --- Application and containerization

#text(fill: luma(80))[Owner: M5 · Sprint 1 · 12 points]

#story("US-01", "FastAPI skeleton with health endpoint", "3 pts · S1 · app · M5")[
  *As a* developer, *I want* a running FastAPI service with a health endpoint,
  *so that* the platform has something concrete to build and deploy.

  *Acceptance criteria*
  - `GET /health` returns 200 with `{"status": "ok"}`.
  - OpenAPI documentation is served at `/docs`.
  - The project runs locally with `uvicorn` and the layout is `app/main.py`.

  *Tasks / sub-tasks*
  - Init the `app/` package, dependencies and a virtual environment.
  - Implement `/health` and the app entry point.
  - Write the local run instructions in the README.

  *Dependencies:* none.
]

#story("US-02", "Items CRUD endpoints", "3 pts · S1 · app · M5")[
  *As a* consumer, *I want* to create, list and read items, *so that* the API does real
  work and the pipeline tests something meaningful.

  *Acceptance criteria*
  - `POST /items` validates the payload and returns the created item.
  - `GET /items` returns the list; `GET /items/{id}` returns 404 for an unknown id.
  - Storage is in memory; models are defined with Pydantic.

  *Tasks / sub-tasks*
  - Pydantic request/response models.
  - Three endpoints with error handling.
  - Manual smoke test with `curl`.

  *Dependencies:* US-01.
]

#story("US-03", "Automated test suite", "3 pts · S1 · app · M5")[
  *As a* developer, *I want* an automated test suite, *so that* the pipeline can reject
  regressions before deployment.

  *Acceptance criteria*
  - pytest covers `/health` and every item endpoint, including the 404 case.
  - Coverage is at least 80% and the suite runs in under 30 seconds.

  *Tasks / sub-tasks*
  - Test fixtures and a `TestClient` setup.
  - Tests for health and items.
  - Coverage configuration and a `pytest -q` command.

  *Dependencies:* US-02.
]

#story("US-04", "Multi-stage Dockerfile and compose", "3 pts · S1 · app · M5")[
  *As a* platform engineer, *I want* the API packaged as a small image, *so that* it can
  run identically on my laptop and in the cluster.

  *Acceptance criteria*
  - Multi-stage build from `python:3.12-slim`, image under 150 MB.
  - The container runs as a non-root user and exposes the API port.
  - `docker compose up` serves the API and a healthcheck is defined.

  *Tasks / sub-tasks*
  - Dockerfile and `.dockerignore`.
  - Compose file for local development.
  - Tag convention `opsnest/api:<short-sha>` documented.

  *Dependencies:* US-01 (parallel with US-02/US-03 is possible).
]

== Epic E2 --- Cloud infrastructure with Terraform

#text(fill: luma(80))[Owner: M2 · Sprints 1--2 · 10 points]

#story("US-05", "Terraform bootstrap", "3 pts · S1 · infra · M2")[
  *As an* infrastructure engineer, *I want* a clean Terraform project skeleton,
  *so that* the AWS environment is declared, versioned and reviewable.

  *Acceptance criteria*
  - `terraform init`, `validate` and `plan` succeed from a fresh clone.
  - Region, instance type and key name are variables with defaults.
  - State files are ignored by Git.

  *Tasks / sub-tasks*
  - `versions.tf`, `providers.tf`, `variables.tf`.
  - `.gitignore` for state and plans.
  - Validate with `terraform plan` before every apply (brief requirement).

  *Dependencies:* none.
]

#story("US-06", "Provision two EC2 instances and the network", "5 pts · S1 · infra · M2")[
  *As an* infrastructure engineer, *I want* a master and a worker VM reachable by SSH,
  *so that* Ansible has real machines to configure.

  *Acceptance criteria*
  - Two Ubuntu 24.04 `t3.micro` instances, tagged `Project=OpsNest`, `Role=master|worker`.
  - SSH key pair created; security group: port 22 from the team IP, 80/443 public,
    Kubernetes/Jenkins ports internal only.
  - Outputs expose both public IPs; `ssh` succeeds on both machines.

  *Tasks / sub-tasks*
  - AMI data source, key pair, instances, security group and rules.
  - Outputs file and tags.
  - First `terraform apply`, then SSH verification.

  *Dependencies:* US-05.
]

#story("US-07", "Cost guardrails and teardown", "2 pts · S2 · infra · M2")[
  *As a* team, *I want* cost guardrails, *so that* the free tier is not exhausted and
  nothing bills us by surprise.

  *Acceptance criteria*
  - A budget alarm is configured (or documented step by step if console-only).
  - Start/stop scripts exist for the two instances.
  - `terraform destroy` is documented and was rehearsed once.

  *Tasks / sub-tasks*
  - `scripts/stop.sh` and `scripts/start.sh`.
  - README section "Cost control".

  *Dependencies:* US-06.
]

== Epic E3 --- Node configuration and k3s cluster

#text(fill: luma(80))[Owner: M3 · Sprints 1--2 · 13 points]

#story("US-08", "Ansible inventory and base role", "3 pts · S1 · cluster · M3")[
  *As a* platform engineer, *I want* both nodes prepared identically,
  *so that* the cluster install is reproducible.

  *Acceptance criteria*
  - Static `hosts.yml` with the master and worker groups, generated from Terraform outputs.
  - The playbook is idempotent (a second run reports no changes).
  - Installs Docker, curl, git, the firewall rules and the deploy user.

  *Tasks / sub-tasks*
  - `ansible.cfg`, inventory, `roles/common`.
  - First run with `--check`, then for real.

  *Dependencies:* US-06.
]

#story("US-09", "Install the k3s server on the master", "5 pts · S1 · cluster · M3")[
  *As a* platform engineer, *I want* a k3s control plane,
  *so that* the cluster can accept workloads.

  *Acceptance criteria*
  - k3s server installed with `--write-kubeconfig-mode 644`.
  - `kubectl get nodes` shows the master as `Ready`.
  - The node token is retrievable for the worker.

  *Tasks / sub-tasks*
  - `roles/k3s-master`.
  - Token retrieval and storage in a protected variable.
  - Verify core pods are healthy.

  *Dependencies:* US-08.
]

#story("US-10", "Join the worker node", "3 pts · S1 · cluster · M3")[
  *As a* platform engineer, *I want* a second node,
  *so that* the cluster is a real master/worker topology as required.

  *Acceptance criteria*
  - The worker is `Ready` and appears in `kubectl get nodes` (two nodes listed).
  - A test nginx pod schedules successfully and is deleted afterwards.

  *Tasks / sub-tasks*
  - `roles/k3s-worker` with the server URL and token.
  - Verification and cleanup of the test pod.

  *Dependencies:* US-09.
]

#story("US-11", "Kubeconfig and cluster validation", "2 pts · S2 · cluster · M3")[
  *As a* developer, *I want* to reach the cluster from my laptop and from Jenkins,
  *so that* I can inspect and deploy.

  *Acceptance criteria*
  - The kubeconfig works locally and with Lens or `kubectl`.
  - `kubectl get pods -A` shows a healthy system namespace.

  *Tasks / sub-tasks*
  - Copy the kubeconfig, document the procedure.
  - Smoke test: create and delete a deployment.

  *Dependencies:* US-10.
]

== Epic E4 --- CI/CD with Jenkins

#text(fill: luma(80))[Owner: M4 · Sprints 2--3 · 18 points]

#story("US-12", "Install Jenkins on the master node", "5 pts · S2 · ci-cd · M4")[
  *As a* CI/CD engineer, *I want* a Jenkins instance with Docker access,
  *so that* the pipeline can build images.

  *Acceptance criteria*
  - Jenkins LTS runs in Docker on the master node with an admin account.
  - Required plugins installed (git, pipeline, docker, credentials).
  - Docker Hub token and kubeconfig stored as credentials; Jenkins is not public.

  *Tasks / sub-tasks*
  - `docker run` command persisted in a small setup script.
  - Plugin installation, credentials, basic hardening.
  - Access documented (SSH tunnel).

  *Dependencies:* US-08.
]

#story("US-13", "Pipeline test stage", "3 pts · S2 · ci-cd · M4")[
  *As a* developer, *I want* the pipeline to lint and test my code,
  *so that* broken code never reaches the cluster.

  *Acceptance criteria*
  - `Jenkinsfile` with checkout, dependency install, `ruff` and `pytest` stages.
  - The build is red when a test fails.

  *Tasks / sub-tasks*
  - Declarative `Jenkinsfile` skeleton and a pipeline job.
  - One deliberately failing commit to prove the red path, then revert.

  *Dependencies:* US-03, US-12.
]

#story("US-14", "Build and push the image", "3 pts · S2 · ci-cd · M4")[
  *As a* CI/CD engineer, *I want* each green build pushed to the registry,
  *so that* deployments always use a tested artifact.

  *Acceptance criteria*
  - The image is tagged with the short commit SHA and pushed to Docker Hub.
  - Credentials never appear in logs or in the repository.

  *Tasks / sub-tasks*
  - Docker login through Jenkins credentials.
  - Build and push stage; tag convention shared with M5.

  *Dependencies:* US-04, US-12.
]

#story("US-15", "Deploy stage to the cluster", "5 pts · S2 · ci-cd · M4")[
  *As a* developer, *I want* Jenkins to deploy each green build,
  *so that* merged changes reach the running platform automatically.

  *Acceptance criteria*
  - `kubectl set image` followed by `kubectl rollout status` succeeds.
  - `/health` returns 200 after deployment.
  - A red test stage blocks the deploy stage.

  *Tasks / sub-tasks*
  - Deploy script using the kubeconfig secret file.
  - Stage wiring and post-deploy health check.

  *Dependencies:* US-11, US-14, US-18.
]

#story("US-16", "Pipeline hardening and rollback", "2 pts · S3 · ci-cd · M4")[
  *As a* team, *I want* a safe, documented pipeline,
  *so that* a bad deployment can be reversed quickly.

  *Acceptance criteria*
  - Rollback (`kubectl rollout undo`) is documented and was tested once.
  - The full pipeline runs in under 10 minutes; a status badge is in the README.

  *Tasks / sub-tasks*
  - Rollback procedure and demo.
  - Timing measurement and badge.

  *Dependencies:* US-15.
]

== Epic E5 --- Kubernetes deployment

#text(fill: luma(80))[Owner: M5 · Sprints 2--3 · 10 points]

#story("US-17", "Namespace, ConfigMap and Secret", "2 pts · S2 · kubernetes · M5")[
  *As a* developer, *I want* an isolated namespace with configuration objects,
  *so that* the app has a clean home and no hardcoded settings.

  *Acceptance criteria*
  - Namespace `opsnest`; a ConfigMap for app settings.
  - A Secret (example values, never real credentials in Git).

  *Tasks / sub-tasks*
  - `namespace.yaml`, `configmap.yaml`, `secret.example.yaml`.

  *Dependencies:* US-11.
]

#story("US-18", "Deployment and Service", "3 pts · S2 · kubernetes · M5")[
  *As a* user, *I want* the API running with two replicas and health probes,
  *so that* Kubernetes can keep it available.

  *Acceptance criteria*
  - Deployment with 2 replicas, readiness/liveness probes on `/health`.
  - CPU/memory requests and limits; `ClusterIP` Service.
  - Image pulled from the registry, not built locally.

  *Tasks / sub-tasks*
  - `deployment.yaml` and `service.yaml`.
  - `kubectl apply -k` or plain apply documented.

  *Dependencies:* US-17, US-14.
]

#story("US-19", "Expose the app through the ingress", "2 pts · S2 · kubernetes · M5")[
  *As a* user, *I want* a browser-reachable URL,
  *so that* the demo is convincing.

  *Acceptance criteria*
  - Traefik Ingress (k3s default) routes to the Service.
  - `/health` and `/docs` are reachable from the browser using the master IP.

  *Tasks / sub-tasks*
  - `ingress.yaml`, verification, README URL section.

  *Dependencies:* US-18.
]

#story("US-20", "Rolling updates and HPA (stretch)", "3 pts · S3 · kubernetes · M5")[
  *As a* platform engineer, *I want* zero-downtime updates and autoscaling,
  *so that* the deployment behaves like a real one.

  *Acceptance criteria*
  - `RollingUpdate` with `maxUnavailable: 0`; HPA on CPU at 60% works under load.

  *Tasks / sub-tasks*
  - `hpa.yaml`, strategy config, a short load test with `hey` or `ab`.

  *Dependencies:* US-18.
]

== Epic E6 --- Monitoring and observability

#text(fill: luma(80))[Owner: M3 (dashboard: M2, logs: M5) · Sprint 3 · 13 points]

#story("US-21", "Deploy kube-prometheus-stack", "5 pts · S3 · monitoring · M3")[
  *As an* operator, *I want* Prometheus and Grafana running in the cluster,
  *so that* the platform is observable.

  *Acceptance criteria*
  - Helm release installed; Prometheus, Grafana and Alertmanager pods healthy.
  - Grafana reachable (port-forward or ingress) with a working data source.

  *Tasks / sub-tasks*
  - Values file, `helm install`, access procedure, retention notes.

  *Dependencies:* US-18.
]

#story("US-22", "App metrics and Grafana dashboard", "5 pts · S3 · monitoring · M2")[
  *As an* operator, *I want* API metrics on a dashboard,
  *so that* load and errors are visible during the demo.

  *Acceptance criteria*
  - `/metrics` exposed and scraped through a ServiceMonitor.
  - Dashboard shows request rate, p95 latency and 5xx errors.

  *Tasks / sub-tasks*
  - Instrument the app (`prometheus-fastapi-instrumentator`).
  - ServiceMonitor and dashboard JSON.

  *Dependencies:* US-21.
]

#story("US-23", "Logs with Loki and Promtail (stretch)", "3 pts · S3 · monitoring · M5")[
  *As an* operator, *I want* pod logs in Grafana,
  *so that* debugging does not require SSH.

  *Acceptance criteria*
  - Loki installed; app logs visible in Grafana Explore with namespace/pod labels.

  *Tasks / sub-tasks*
  - Helm install, queries documented.

  *Dependencies:* US-21.
]

== Epic E7 --- Documentation and delivery

#text(fill: luma(80))[Owner: M2 (PO) · Sprints 1--3 · 13 points]

#story("US-24", "Architecture diagram", "2 pts · S1 · docs · M2")[
  *As a* reader, *I want* a clear architecture diagram,
  *so that* the infrastructure is understandable in one glance.

  *Acceptance criteria*
  - drawio source in `docs/` plus an exported PNG used in the report.
  - Shows workstation, AWS VMs, cluster, registry, Jenkins and monitoring.

  *Tasks / sub-tasks*
  - Draft during Sprint 0/1, review with the team.

  *Dependencies:* none.
]

#story("US-25", "Reproduction guide", "3 pts · S3 · docs · M3")[
  *As a* newcomer, *I want* a step-by-step README,
  *so that* the platform can be rebuilt without asking the team.

  *Acceptance criteria*
  - Prerequisites, commands in order (Terraform → Ansible → Jenkins → k8s → monitoring).
  - Troubleshooting table and teardown instructions.
  - Tested by a teammate on a clean shell.

  *Tasks / sub-tasks*
  - Write, review, test the instructions.

  *Dependencies:* all infrastructure stories.
]

#story("US-26", "Full rebuild test", "3 pts · S3 · docs · M3")[
  *As a* team, *I want* to destroy and recreate everything once,
  *so that* "reproducible" is proven, not claimed.

  *Acceptance criteria*
  - From scratch, the platform deploys the app again; evidence is captured.
  - The test is time-boxed to one day.

  *Tasks / sub-tasks*
  - Rehearse, capture screenshots and logs, fix the gaps found.

  *Dependencies:* US-15, US-21, US-25.
]

#story("US-27", "Final report and 10-minute presentation", "5 pts · S3 · docs · M2")[
  *As a* team, *I want* a complete report and a rehearsed demo,
  *so that* we meet the deliverable requirements.

  *Acceptance criteria*
  - The report covers the brief's sections a–f.
  - 10-minute slide deck with a demo script and fallback screenshots.

  *Tasks / sub-tasks*
  - Outline, writing, slides, rehearsal (twice).

  *Dependencies:* everything.
]

// ============================================================
// 7. JIRA CONFIGURATION
// ============================================================

= Jira configuration

== Project settings

#tbl(
  (auto, 1fr),
  [*Setting*], [*Value*],
  [Project name], [OpsNest],
  [Key], [OPSN],
  [Template], [Scrum (backlog, board, sprints)],
  [Issue types], [Epic, Story, Task, Sub-task, Bug, Spike],
  [Components], [app, infra, cluster, ci-cd, kubernetes, monitoring, docs],
  [Labels], [`stretch`, `blocked`, `aws`, `demo`],
  [Fields in use], [Story points, Epic link, Sprint, Assignee, Priority],
)

== Workflow and board

Board columns: *Backlog → To Do → In Progress → In Review → Done*, with a *Blocked*
flag on any issue waiting for a dependency.

- Only the PO orders the backlog; anyone can move their own issue to *In Progress*.
- *In Review* means an open pull request exists.
- *Done* follows the Definition of Done (section 5.3) --- not just "code written".
- Swimlanes by epic on the board; sprint view filtered to the active sprint.

== Naming conventions and Git integration

- Summary format: `[E2] Provision two EC2 instances with Terraform`.
- Branch: `feat/OPSN-6-terraform-vms`; fix branches: `fix/OPSN-15-deploy-script`.
- Commit: `OPSN-6 provision master and worker VMs` --- Jira picks up the key and links
  the commit automatically (smart commits can even move the issue).
- Pull request title contains the key; one PR = one story where possible.

== Example issue

#block(fill: subtle, inset: 10pt, radius: 3pt, width: 100%)[
  ```text
  OPSN-15 · [E4] Pipeline deploys the app to k3s
  Type: Story        Component: ci-cd      Points: 5
  Sprint: Sprint 2   Assignee: M4          Priority: High
  Epic link: E4 – CI/CD

  As a developer, I want Jenkins to deploy each green build to the
  cluster, so that merged changes reach the running platform.

  Acceptance criteria
    [ ] Given a green build on main, the Deployment image tag equals
        the short commit SHA.
    [ ] kubectl rollout status succeeds and GET /health returns 200.
    [ ] A red test stage blocks the deploy stage.
    [ ] Docker Hub token and kubeconfig live in Jenkins credentials.

  Tasks / sub-tasks
    [ ] Task: add build & push stage
    [ ] Task: store kubeconfig as a Jenkins secret file
    [ ] Task: write deploy script (kubectl set image)
    [ ] Task: document rollback (kubectl rollout undo)

  Dependencies: OPSN-9 (kubeconfig), OPSN-12 (Jenkins installed)
  ```
]

== Reporting for the management course

- *Sprint burndown* --- remaining points per day, exported at each sprint end.
- *Velocity chart* --- planned vs completed points; used to adjust the next sprint.
- *Sprint report* --- completed, incomplete and moved stories with a short comment.
- *Cumulative flow* --- optional, shows where work piles up (review, blocked).

These four screenshots plus the retrospective notes are the evidence for the Jira/Scrum
deliverable of the parallel course.

// ============================================================
// 8. DELIVERY PLAN
// ============================================================

= Delivery plan

== Sprint goals

- *Sprint 1* --- "The app is containerized and the AWS environment exists."
  Demo: `docker run` locally, `terraform output`, master node `Ready`.
- *Sprint 2* --- "The cluster is complete and delivery is automated."
  Demo: a push triggers Jenkins → the app is reachable in the browser.
- *Sprint 3* --- "The platform is observable, reproducible and documented."
  Demo: Grafana dashboard + full rebuild evidence + report and slides.

== Milestones

#tbl(
  (auto, auto, 1fr),
  [*Milestone*], [*Date*], [*Proof*],
  [MS-1 Infra up], [22 Dec], [Terraform outputs + `kubectl get nodes` (master)],
  [MS-2 End-to-end deploy], [26 Dec], [Jenkins build URL + app URL],
  [MS-3 Reproducible + documented], [29 Dec], [Rebuild log + Grafana screenshot + report],
  [Submission], [30 Dec], [PDF report, slides, repository link],
)

// ============================================================
// 9. RISKS AND MITIGATIONS
// ============================================================

= Risks and mitigations

#tbl(
  (1fr, auto, auto, 2fr),
  [*Risk*], [*Likelihood*], [*Impact*], [*Mitigation*],
  [AWS free tier exhausted / unexpected billing], [Medium], [High],
  [Budget alarm, stop instances when idle, `t3.micro` only, destroy after the demo],
  [k3s unstable on 1 GB RAM instances], [Medium], [High],
  [k3s instead of kubeadm, disable unused components, monitor memory],
  [Jenkins setup takes too long], [High], [Medium],
  [Timebox to 1.5 days, M4 dedicated, Jenkinsfile kept portable],
  [Coordination overhead across 5 people], [Medium], [High],
  [One owner per area, Jira single source of truth, PR reviews, one shared environment],
  [Manual changes cause drift], [Medium], [Medium],
  ["No manual change on nodes" rule, destroy/recreate test (US-26)],
  [Member availability (other project, exams)], [High], [Medium],
  [Capacity assumption stated, stretch stories droppable],
  [Deadline 30 December], [Medium], [High],
  [Scope freeze after Sprint 2, buffer day, monitoring optional per the brief],
  [Lost credentials or kubeconfig], [Low], [Medium],
  [Shared password manager, documented recovery procedure],
)

// ============================================================
// 10. DELIVERABLES AND ACCEPTANCE
// ============================================================

= Deliverables and acceptance

#tbl(
  (auto, 1fr, auto),
  [*Deliverable (brief)*], [*Content*], [*Epic*],
  [a. Source + Dockerfile], [FastAPI app, tests, Dockerfile, compose], [E1],
  [b. Pipeline], [`Jenkinsfile`, deploy script, credentials doc], [E4],
  [c. Terraform + Ansible], [Variables, outputs, playbooks, roles, inventory], [E2, E3],
  [d. Kubernetes manifests], [Namespace, Deployment, Service, Ingress, HPA], [E5],
  [e. Monitoring], [Helm values, dashboard, service monitor], [E6],
  [f. Documentation], [README, architecture diagram, report, slides], [E7],
  [Presentation], [10 minutes with live demo and fallback screenshots], [E7],
)

The project is accepted when the three milestones are met and every row of this table
exists in the repository and in the report.

// ============================================================
// APPENDICES
// ============================================================

= Appendix A --- Story point scale

#tbl(
  (auto, 1fr),
  [*Points*], [*Meaning*],
  [1], [Trivial: a config line, a documentation fix],
  [2], [Small: one file, no unknown],
  [3], [Normal: a small feature with tests],
  [5], [Large: crosses several files or tools, some unknowns],
  [8], [Very large: split it if possible],
  [13], [Epic-sized: must be split before entering a sprint],
)

= Appendix B --- Story index

#tbl(
  (auto, auto, auto, auto, auto),
  [*ID*], [*Epic*], [*Points*], [*Sprint*], [*Owner*],
  [US-01], [E1], [3], [S1], [M5],
  [US-02], [E1], [3], [S1], [M5],
  [US-03], [E1], [3], [S1], [M5],
  [US-04], [E1], [3], [S1], [M5],
  [US-05], [E2], [3], [S1], [M2],
  [US-06], [E2], [5], [S1], [M2],
  [US-07], [E2], [2], [S2], [M2],
  [US-08], [E3], [3], [S1], [M3],
  [US-09], [E3], [5], [S1], [M3],
  [US-10], [E3], [3], [S1], [M3],
  [US-11], [E3], [2], [S2], [M3],
  [US-12], [E4], [5], [S2], [M4],
  [US-13], [E4], [3], [S2], [M4],
  [US-14], [E4], [3], [S2], [M4],
  [US-15], [E4], [5], [S2], [M4],
  [US-16], [E4], [2], [S3], [M4],
  [US-17], [E5], [2], [S2], [M5],
  [US-18], [E5], [3], [S2], [M5],
  [US-19], [E5], [2], [S2], [M5],
  [US-20], [E5], [3], [S3], [M5],
  [US-21], [E6], [5], [S3], [M3],
  [US-22], [E6], [5], [S3], [M2],
  [US-23], [E6], [3], [S3], [M5],
  [US-24], [E7], [2], [S1], [M2],
  [US-25], [E7], [3], [S3], [M3],
  [US-26], [E7], [3], [S3], [M3],
  [US-27], [E7], [5], [S3], [M2],
  [*Total*], [7 epics], [*89*], [3], [5],
)
