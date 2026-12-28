# Accessing Jenkins

Jenkins LTS runs in Docker on the master node (`opsnest-jenkins` container),
built from `jenkins/Dockerfile` and started by `scripts/setup-jenkins.sh`.
It is **not public**: the container publishes its ports on the master's
loopback interface only (`127.0.0.1:8080`, `127.0.0.1:50000`), and no
security-group rule opens them. Access is through an SSH tunnel.

## Prerequisites

- Instances running: `./scripts/start.sh` from the repo root
- SSH key loaded: `ssh-add ~/.ssh/opsnest`
- Jenkins installed: `./scripts/setup-jenkins.sh` from the repo root
  (builds the image on the master and (re)creates the container; state in
  `/opt/jenkins/jenkins_home` survives container recreation)

## Open the UI (SSH tunnel)

From your workstation, in a dedicated terminal:

```bash
ssh -i ~/.ssh/opsnest -N -L 8080:127.0.0.1:8080 ubuntu@<MASTER_IP>
```

Then open <http://localhost:8080> and log in with the Jenkins admin account.
The master IP is stable (Elastic IP); it is also printed by
`./scripts/start.sh`.

On a brand-new `jenkins_home`, Jenkins first asks for the unlock password in
`/opt/jenkins/jenkins_home/secrets/initialAdminPassword` on the master
(`sudo cat ...`), then offers admin-user creation. Our deployment is already
initialized, so normal logins apply.

## Credentials stored in Jenkins

Created once by the AWS account owner via the UI (Manage Jenkins →
Credentials → System → Global); never commit these values to Git:

- `dockerhub-creds` — Username with password: Docker Hub username + a
  personal access token with Read & Write scope (used to push images).
- `kubeconfig` — Secret file: a copy of the master's
  `/etc/rancher/k3s/k3s.yaml` with the server rewritten to
  `https://host.docker.internal:6443` (from inside the Jenkins container,
  `127.0.0.1` would be the container itself; `host.docker.internal` is the
  master host where k3s listens).

## Verify

On the master:

```bash
sudo docker ps                                        # opsnest-jenkins Up, ports on 127.0.0.1 only
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/login   # 200
sudo docker exec opsnest-jenkins docker ps            # talks to the host daemon via the socket
sudo docker exec opsnest-jenkins kubectl version --client
sudo docker stats --no-stream opsnest-jenkins         # watch memory: 900m limit on a 2 GB node
```

## Security notes

- Never open ports 8080/50000 in the AWS security group; the tunnel above
  is the only intended access path.
- Never commit the Docker Hub token, the kubeconfig, `jenkins_home`, or the
  initial admin password.
- The built-in node runs a single executor to protect the small master node
  during pipeline builds; prune dangling Docker images on the master
  (`sudo docker image prune -f`) when disk space gets tight.
