#!/bin/bash
# One-time setup for the Ubuntu university PC: Java 17, Git, Docker, Ansible, Jenkins, Terraform.
set -e

sudo apt update
sudo apt install -y fontconfig openjdk-17-jre git ansible docker.io \
    gnupg software-properties-common wget curl

# ---------- Jenkins ----------
sudo wget -O /usr/share/keyrings/jenkins-keyring.asc \
    https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | \
    sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update && sudo apt install -y jenkins

# ---------- Terraform ----------
wget -O- https://apt.releases.hashicorp.com/gpg | \
    sudo gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
    sudo tee /etc/apt/sources.list.d/hashicorp.list > /dev/null
sudo apt update && sudo apt install -y terraform

# ---------- Let Jenkins use Docker ----------
sudo usermod -aG docker jenkins
sudo systemctl enable --now docker jenkins
sudo systemctl restart jenkins

echo ""
echo "Versions:"
java -version 2>&1 | head -1
docker --version
terraform -version | head -1
ansible --version | head -1

echo ""
echo "Jenkins admin password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
