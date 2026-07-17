# CI/CD Pipeline with Jenkins, Ansible, and Docker

This repository contains a working example of a CI/CD pipeline for a static website. The main idea is simple:

- push changes to GitHub,
- Jenkins runs the pipeline,
- Ansible deploys the site to a Docker host.

The `website/` folder contains the frontend files, and the rest of the repo is built around deployment automation.

---

## What is included

- `Dockerfile` — builds the website image with Nginx
- `Jenkinsfile` — defines the CI/CD pipeline steps
- `ansible/` — inventory, config, and deployment playbook
- `scripts/` — helper scripts for setup and installation
- `website/` — the static website files
- `screenshots/` — images for documentation or demo use

---

## How it works

1. Push code to GitHub.
2. GitHub sends a webhook to Jenkins.
3. Jenkins checks out the repository.
4. Jenkins triggers the Ansible playbook.
5. Ansible copies the website files to the target host.
6. The playbook builds the Docker image and starts the container.
7. The updated website is live.

---

## Project structure

```text
ansible-jenkins-cicd-pipeline/
│
├── Dockerfile
├── Jenkinsfile
├── README.md
├── ansible/
│   ├── ansible.cfg
│   ├── inventory.ini
│   └── deployment.yaml
├── scripts/
│   ├── install_jenkins.sh
│   ├── install_docker.sh
│   ├── setup_ssh.sh
│   └── configure_ansible.sh
├── website/
│   ├── index.html
│   ├── css/
│   ├── js/
│   └── images/
└── screenshots/
    ├── architecture.png
    ├── jenkins-success.png
    └── website-output.png
```

---

## Setup overview

This example uses two roles:

- a Jenkins/Ansible host for automation
- a Docker host for serving the website

You can run this on AWS EC2 or any Linux servers with SSH access.

---

## Quick setup

### 1. Install Jenkins and Ansible

On the Jenkins host:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y openjdk-21-jdk fontconfig

curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/ | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt update
sudo apt install -y jenkins
sudo systemctl enable --now jenkins

sudo apt install -y software-properties-common
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install -y ansible
ansible-galaxy collection install community.docker
```

### 2. Install Docker

On the Docker host:

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo \"$VERSION_CODENAME\") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin python3-pip python3-docker
sudo usermod -aG docker ubuntu
newgrp docker
```

### 3. Set up SSH access

Generate an SSH key for the Jenkins user:

```bash
sudo su -s /bin/bash jenkins
ssh-keygen -t rsa -b 4096
cat ~/.ssh/id_rsa.pub
```

Copy the public key to `/home/ubuntu/.ssh/authorized_keys` on the Docker host.

Verify access:

```bash
ssh ubuntu@<DOCKER_SERVER_PRIVATE_IP>
```

---

## Ansible configuration

### `ansible/inventory.ini`

```ini
[docker_servers]
<DOCKER_SERVER_PRIVATE_IP> ansible_user=ubuntu
```

### `ansible/ansible.cfg`

```ini
[defaults]
host_key_checking = False
inventory = inventory.ini
```

---

## Deployment playbook

The playbook in `ansible/deployment.yaml`:

- creates the target folder,
- copies the website files,
- removes the old container,
- rebuilds the Docker image,
- starts the new container.

---

## Dockerfile

This project uses a small Nginx image to serve the site:

```dockerfile
FROM nginx:alpine
COPY . /usr/share/nginx/html
```

---

## Jenkins pipeline

The `Jenkinsfile` checks out the repository and runs the deployment playbook:

```groovy
pipeline {
    agent any

    stages {
        stage('Checkout Code') {
            steps {
                git branch: 'main', url: 'https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git'
            }
        }

        stage('Deploy') {
            steps {
                sh 'ansible-playbook ansible/deployment.yaml'
            }
        }
    }
}
```

Make sure to update the GitHub repo URL before running this pipeline.

---

## GitHub webhook

Add a webhook in GitHub using:

- Payload URL: `http://<JENKINS_PUBLIC_IP>:8080/github-webhook/`
- Content type: `application/json`

---

## Deploying changes

When the repo is ready:

```bash
git add .
git commit -m "Update website"
git push origin main
```

Jenkins should detect the push and deploy the update.

---

## Notes

- `website/` contains the static website.
- `ansible/` contains the deployment logic.
- `scripts/` contains setup helpers.
- `screenshots/` contains documentation images.

Feel free to adjust the inventory and Jenkins settings for your environment.
