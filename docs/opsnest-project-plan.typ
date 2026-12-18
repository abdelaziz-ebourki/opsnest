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


== Epic E2 --- Cloud infrastructure with Terraform

#text(fill: luma(80))[Owner: M2 · Sprints 1--2 · 10 points]


== Epic E3 --- Node configuration and k3s cluster

#text(fill: luma(80))[Owner: M3 · Sprints 1--2 · 13 points]


== Epic E4 --- CI/CD with Jenkins

#text(fill: luma(80))[Owner: M4 · Sprints 2--3 · 18 points]


== Epic E5 --- Kubernetes deployment

#text(fill: luma(80))[Owner: M5 · Sprints 2--3 · 10 points]


== Epic E6 --- Monitoring and observability

#text(fill: luma(80))[Owner: M3 (dashboard: M2, logs: M5) · Sprint 3 · 13 points]


== Epic E7 --- Documentation and delivery

#text(fill: luma(80))[Owner: M2 (PO) · Sprints 1--3 · 13 points]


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
