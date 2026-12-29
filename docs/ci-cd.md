# CI/CD pipeline (Jenkins)

Jenkins runs in Docker on the master node; access is through an SSH tunnel —
see [jenkins-access.md](jenkins-access.md). The pipeline definition lives in
`jenkins/Jenkinsfile` (job `opsnest`, Script Path `jenkins/Jenkinsfile`).

## Stages

| Stage | What it does |
| --- | --- |
| Checkout | `checkout scm` (this stage’s branch is the job’s configured branch specifier) |
| Quality → Install dependencies | In a `python:3.12-slim` Docker agent (same base image as the app): `python -m venv .venv`, then `pip install -r app/requirements-dev.txt` |
| Quality → Lint | `.venv/bin/python -m ruff check .` |
| Quality → Test | `.venv/bin/python -m pytest` (options from `pytest.ini`: testpaths `app`, coverage) |
| Build and push | Log in to Docker Hub with the `dockerhub-creds` credential (masked, via stdin), `docker build`, tag `realabdelaziz/opsnest-api:<short-sha>`, `docker push`, logout, prune dangling images |
| Deploy | With the `kubeconfig` secret-file credential: `kubectl set image deployment/opsnest api=realabdelaziz/opsnest-api:<short-sha> -n opsnest`, `kubectl rollout status --timeout=180s`, then verify `/health` via `kubectl exec` |

Quality runs first, so a red lint or test blocks the push and the deploy by
construction — no image is published for broken code.

## Triggering

Manual for now: open the Jenkins UI through the tunnel and click
**Build Now** on job `opsnest`. There is no GitHub webhook because Jenkins is
deliberately not public; “Poll SCM” can be enabled in the job config later if
automatic builds are wanted. `disableConcurrentBuilds`,
a 20-minute timeout, and keeping only the last 10 builds protect the small
master node.

## Images

- Repository: <https://hub.docker.com/r/realabdelaziz/opsnest-api> (public)
- Tag: short Git SHA of the built commit (`git rev-parse --short HEAD`)
- Only commits that pass lint + tests are built and pushed, and the Deploy
  stage always deploys the exact tag built in the same run.

## Timing evidence

Measured from Jenkins build records (`jobs/opsnest/builds/<n>/build.xml`):

| Build | Result | Duration | Commit | Notes |
| --- | --- | --- | --- | --- |
| #2 | FAILURE | 25s | `1d85868` | Intentional red-path test failure (Quality/Test) |
| #3 | SUCCESS | 25s | `c2324f6` | Quality-only pipeline after revert |
| #6 | FAILURE | 86s | `15b5024` | First full pipeline: push succeeded, Deploy failed on TLS hostname verification (see below) |
| #7 | SUCCESS | 110.8s (1m51s) | `2682cd8` | First full green run: lint, tests, build, push, deploy, `/health` OK |

The full pipeline requirement (< 10 minutes) is met with wide margin on this
hardware; first-ever runs that must pull base images take longer.

## Rollback

Every Deploy stage `kubectl set image` creates a new Deployment revision, so
rolling back is a standard Kubernetes operation (using any kubeconfig for the
cluster, e.g. the tunnel procedure in [cluster-access.md](cluster-access.md)):

```bash
kubectl rollout history deployment/opsnest -n opsnest
kubectl rollout undo deployment/opsnest -n opsnest        # previous revision
kubectl rollout undo deployment/opsnest -n opsnest --to-revision=<N>
kubectl rollout status deployment/opsnest -n opsnest --timeout=180s
kubectl exec -n opsnest -c api deploy/opsnest -- \
  python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8000/health', timeout=10).read().decode())"
```

Tested 2026-12-29: revision 3 was created by setting the older pushed image
`realabdelaziz/opsnest-api:15b5024`; `kubectl rollout undo` then returned the
Deployment to `2682cd8` (recorded as revision 4), rollout completed, pods
`2/2 Running`, and `/health` returned `{"status":"ok"}`.

Notes and cautions:

- Rollback only works to revisions whose image exists on Docker Hub — true
  for every pipeline-deployed revision, not for the initial manifest
  placeholder `:dev`.
- `kubectl rollout undo` warns that the Deployment was previously managed
  with `kubectl apply` (the `last-applied-configuration` annotation). After
  pipeline deploys or rollbacks, re-running `kubectl apply -k k8s/` would
  reset the image to the manifest placeholder — don’t apply manifests
  blindly over a pipeline-managed Deployment; the pipeline is the source of
  truth for the image tag.

## Known gotchas

- **TLS hostname for Jenkins → API:** the Jenkins-stored kubeconfig uses
  `https://host.docker.internal:6443` (from inside the Jenkins container,
  `127.0.0.1` would be the container itself). The k3s apiserver certificate
  carries `--tls-san host.docker.internal` via the `k3s-master` Ansible role
  (systemd drop-in on existing nodes); without it, `kubectl` in the Deploy
  stage fails certificate verification even though plain `curl -k` succeeds.
  Plain `curl` will still report an untrusted private-CA chain — expected;
  `kubectl` uses the CA from the kubeconfig.
- **Master disk:** image layers accumulate on the master’s small root disk.
  The pipeline prunes dangling images after each push; run
  `sudo docker image prune -f` manually when space gets tight.
