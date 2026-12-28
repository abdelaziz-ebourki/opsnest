# Custom Jenkins LTS image for OpsNest: Docker client + kubectl + baked plugins.
# The base image is pinned by digest for reproducible rebuilds; bump the
# digest deliberately when updating Jenkins LTS.
# Note: on Debian trixie the Docker client lives in the separate docker-cli
# package (docker.io alone ships no client binary), so both are installed.
# The daemon is NOT run in this image: builds talk to the host daemon
# through the mounted /var/run/docker.sock (see scripts/setup-jenkins.sh).
FROM jenkins/jenkins:lts@sha256:161ec15b027ea80911256552191034bf2aaede1aa39dd06ca1fef60d9b585be5
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends docker.io docker-cli git ca-certificates curl \
 && rm -rf /var/lib/apt/lists/*
RUN STABLE=$(curl -Ls https://dl.k8s.io/release/stable.txt) \
 && curl -fsSLO "https://dl.k8s.io/release/${STABLE}/bin/linux/amd64/kubectl" \
 && install -m 0755 kubectl /usr/local/bin/kubectl \
 && rm kubectl
COPY plugins.txt /tmp/plugins.txt
RUN jenkins-plugin-cli --plugin-file /tmp/plugins.txt
USER jenkins
