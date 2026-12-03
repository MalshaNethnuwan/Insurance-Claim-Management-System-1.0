#!/bin/bash
# One-time setup for the Ubuntu university PC:
# Java 21, Git, Docker (+ buildx), Ansible, Jenkins LTS, Terraform.
set -e

echo "=== 1/5 Base packages (Java 21, Git, Docker, Ansible) ==="
sudo apt update
sudo apt install -y fontconfig openjdk-21-jre git ansible docker.io \
    gnupg software-properties-common wget curl lsb-release

# BuildKit/buildx is needed for "FROM --platform=$BUILDPLATFORM" in the Dockerfiles
sudo apt install -y docker-buildx || sudo apt install -y docker-buildx-plugin || \
    echo "WARNING: docker-buildx package not found - see the guide's troubleshooting table"

echo "=== 2/5 Jenkins LTS (2026 signing key) ==="
sudo mkdir -p /etc/apt/keyrings
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
    https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | \
    sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update && sudo apt install -y jenkins

echo "=== 3/5 Terraform ==="
wget -O- https://apt.releases.hashicorp.com/gpg | \
    sudo gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
    sudo tee /etc/apt/sources.list.d/hashicorp.list > /dev/null
sudo apt update && sudo apt install -y terraform

echo "=== 4/5 Let Jenkins use Docker ==="
sudo usermod -aG docker jenkins
sudo systemctl enable --now docker
sudo systemctl enable jenkins
sudo systemctl restart jenkins

echo "=== 5/5 Versions ==="
java -version 2>&1 | head -1
docker --version
docker buildx version 2>/dev/null || echo "buildx: NOT FOUND"
terraform -version | head -1
ansible --version | head -1
systemctl is-active jenkins

echo ""
echo "Jenkins admin password (copy this):"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
