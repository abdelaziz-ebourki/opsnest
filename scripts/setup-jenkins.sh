#!/usr/bin/env bash
# Build the custom Jenkins image on the master and (re)create the container.
# Run from your workstation (not on the master). Persistent state lives in
# /opt/jenkins/jenkins_home on the master, so recreating the container
# preserves the admin user, credentials, and jobs.
# The image is built BEFORE the running container is replaced, so a failed
# build leaves the current Jenkins untouched.
set -euo pipefail

export AWS_PROFILE="${AWS_PROFILE:-main-iam-user}"
export AWS_EC2_METADATA_DISABLED=true

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SSH_KEY="${SSH_KEY:-$HOME/.ssh/opsnest}"
MASTER_IP="${MASTER_IP:-$(terraform -chdir="$ROOT/terraform" output -raw master_public_ip)}"

SSH=(ssh -i "$SSH_KEY" -o ConnectTimeout=20 "ubuntu@${MASTER_IP}")
SCP=(scp -i "$SSH_KEY" -o ConnectTimeout=20)

echo "Preparing Jenkins directories on master ${MASTER_IP}..."
"${SSH[@]}" 'sudo mkdir -p /opt/jenkins/jenkins_home /opt/jenkins/build && sudo chown 1000:1000 /opt/jenkins/jenkins_home && sudo chown ubuntu:ubuntu /opt/jenkins/build && sudo rm -f /opt/jenkins/build/Dockerfile /opt/jenkins/build/plugins.txt'

echo "Copying build context (jenkins/Dockerfile, jenkins/plugins.txt)..."
"${SCP[@]}" "$ROOT/jenkins/Dockerfile" "$ROOT/jenkins/plugins.txt" "ubuntu@${MASTER_IP}:/opt/jenkins/build/"

echo "Building opsnest/jenkins:lts on the master..."
"${SSH[@]}" 'sudo docker build -t opsnest/jenkins:lts /opt/jenkins/build'

echo "(Re)creating the Jenkins container (state in /opt/jenkins/jenkins_home is preserved)..."
"${SSH[@]}" 'bash -s' <<'EOS'
sudo docker rm -f opsnest-jenkins >/dev/null 2>&1 || true
sudo docker run -d --name opsnest-jenkins --restart unless-stopped \
  --memory=900m --memory-swap=900m \
  --publish 127.0.0.1:8080:8080 --publish 127.0.0.1:50000:50000 \
  --add-host=host.docker.internal:host-gateway \
  --volume /opt/jenkins/jenkins_home:/var/jenkins_home \
  --volume /var/run/docker.sock:/var/run/docker.sock \
  --group-add "$(stat -c %g /var/run/docker.sock)" \
  --env JAVA_OPTS="-Xms256m -Xmx512m -Djava.awt.headless=true" \
  opsnest/jenkins:lts
for i in $(seq 1 30); do
  code=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/login || true)
  [ "$code" = 200 ] && break
  sleep 5
done
if [ "$code" != 200 ]; then
  echo "Jenkins did not come up (last HTTP code: $code). Last logs:"
  sudo docker logs --tail 50 opsnest-jenkins
  exit 1
fi
sudo docker image prune -f >/dev/null || true
echo "Jenkins login page ready (HTTP $code)."
EOS

cat <<EOF
Jenkins is running on the master, bound to loopback only. Access it through
an SSH tunnel from your workstation:

  ssh -i ~/.ssh/opsnest -N -L 8080:127.0.0.1:8080 ubuntu@${MASTER_IP}

then open http://localhost:8080 and log in with the Jenkins admin account.
See docs/jenkins-access.md for details.
EOF
