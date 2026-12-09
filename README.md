# Operation Horizon Rocket

> DevOps Bootcamp Final Project | HazwanTech

## 1. Project Overview

Operation Horizon Rocket is an end-to-end DevOps project
designed to demonstrate infrastructure provisioning,
configuration management, containerised application deployment,
system monitoring, and CI/CD using AWS and open-source tools.

The project consists of three EC2 instances deployed across
public and private subnets within an AWS VPC.

Infrastructure is managed using Terraform, while Ansible
automates server configuration and application deployment.

## 2. Project Objectives

- Provision AWS infrastructure using Terraform.
- Automate server configuration using Ansible.
- Build and deploy a containerised web application using Docker.
- Store application images in Amazon ECR.
- Monitor system metrics using Prometheus and Grafana.
- Configure domain access using Cloudflare DNS and Tunnel.
- Publish project documentation using GitHub Actions and GitHub Pages.

## 3. Project URLs

| Service | URL | Status |
|---|---|---|
| ORBIT - Application | https://orbit.hazwantech.my | Live — HTTP 200 |
| RADAR - Monitoring | https://radar.hazwantech.my | Live — Grafana login |
| GitHub Repository | https://github.com/john1589/devops-bootcamp-project | Available |
| GitHub Pages | https://john1589.github.io/devops-bootcamp-project/ | Live — documentation update pending merge |


## 4. Infrastructure Architecture

The following diagram represents the deployed infrastructure
architecture for Operation Horizon Rocket.

![aws-architecture](assets/diagrams/aws-architecture.svg)

### Architecture Summary

- The Web Server is located in the public subnet and uses an Elastic IP.
- The Ansible Controller and Monitoring Server are located in the private subnet.
- AWS Systems Manager provides remote administration without exposing public SSH.
- Ansible manages the target servers through private IP addresses.
- Prometheus collects system metrics from the Web Server on TCP port 9100.
- Cloudflare Tunnel provides access to Grafana without exposing the Monitoring Server directly to the internet.
- Amazon S3 stores Terraform remote state.
- Amazon ECR stores the application container image.

**Deployment status:** AWS Test B completed; application and monitoring access verified on 9 December 2026.



## 5. Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Amazon S3 | Terraform remote state and state locking |
| AWS IAM | Identity and access management |
| AWS Systems Manager | Secure remote administration |
| Ansible | Configuration management |
| Docker | Application containerisation |
| Docker Compose | Monitoring stack deployment |
| Amazon ECR | Private container registry |
| Nginx | Web application server |
| Node Exporter | System metrics collection |
| Prometheus | Metrics monitoring |
| Grafana | Monitoring dashboards |
| Cloudflare | DNS, SSL/TLS and secure tunnel |
| Git | Version control |
| GitHub Actions | CI/CD automation |
| GitHub Pages | Documentation hosting |


## 6. AWS Infrastructure

### 6.1 Network Configuration

| Resource | Configuration |
|---|---|
| AWS Region | ap-southeast-1 (Singapore) |
| Availability Zone | ap-southeast-1a |
| VPC | devops-vpc |
| VPC CIDR | 10.0.0.0/24 |
| Public Subnet | devops-public-subnet |
| Public CIDR | 10.0.0.0/25 |
| Private Subnet | devops-private-subnet |
| Private CIDR | 10.0.0.128/25 |
| Internet Gateway | devops-igw |
| NAT Gateway | devops-ngw |
| Public Route Table | devops-public-route |
| Private Route Table | devops-private-route |

### 6.2 EC2 Instances

| Instance | Instance Type | Private IP | Subnet | Public Access |
|---|---|---|---|---|
| Web Server | t3.micro | 10.0.0.5 | Public | Elastic IP |
| Ansible Controller | t3.micro | 10.0.0.135 | Private | None |
| Monitoring Server | t3.small | 10.0.0.136 | Private | None (Grafana via Cloudflare Tunnel) |

All three instances use Ubuntu 24.04 LTS. Root EBS volumes use encrypted gp3 storage (Web: 16 GiB; Controller: 8 GiB; Monitoring: 16 GiB). The Web Server uses a dedicated Elastic IP; neither private server has a public IP.

The public route table sends internet-bound traffic to the Internet Gateway; the private route table uses the NAT Gateway.

### 6.3 Security Groups

#### Public Security Group - devops-public-sg

| Protocol | Port | Source | Purpose |
|---|---|---|---|
| TCP | 80 | 0.0.0.0/0 | Web application |
| TCP | 22 | 10.0.0.0/24 | Internal SSH |
| TCP | 9100 | 10.0.0.136/32 | Prometheus metrics collection |

#### Private Security Group - devops-private-sg

| Protocol | Port | Source | Purpose |
|---|---|---|---|
| TCP | 22 | 10.0.0.0/24 | Internal SSH |

Both security groups allow outbound IPv4 traffic.

The Monitoring Server and Ansible Controller do not
require public IP addresses.

### 6.4 Terraform Remote Backend

Terraform state is stored remotely using Amazon S3.

- State versioning enabled.
- Server-side encryption enabled.
- Public access blocked.
- Native S3 state locking enabled (`use_lockfile = true`).
- Bucket: `devops-bootcamp-terraform-hazwan`; state key: `final-project/terraform.tfstate`.

### 6.5 Identity and Access Management

AWS IAM roles and instance profiles provide permissions
to EC2 instances without storing static AWS credentials
on the servers.

- Controller and Monitoring: Systems Manager access.
- Web Server: Systems Manager and ECR image pull access.

### 6.6 Infrastructure Status

The network foundation and S3 remote backend have been
verified during AWS Test A.

AWS Test B provisioned the remaining 16 Terraform resources, including three EC2 instances, NAT Gateway, IAM resources, ECR, Elastic IPs and the generated inventory. After correcting the Web Server public-IP attribute drift, the final Terraform plan reported no changes. All three instances were reported online in Systems Manager.


## 7. Repository Structure

```text
devops-bootcamp-project/
├── app/
│   ├── Dockerfile
│   ├── .dockerignore
│   └── Application source files
├── terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── network.tf
│   ├── security.tf
│   ├── data.tf
│   ├── ec2.tf
│   ├── iam.tf
│   ├── ecr.tf
│   ├── inventory.tf
│   ├── inventory.ini.tftpl
│   └── outputs.tf
├── ansible/
│   ├── ansible.cfg
│   ├── requirements.yml
│   ├── playbook-docker.yaml
│   ├── playbook-app.yaml
│   ├── playbook-exporter.yaml
│   ├── playbook-stack.yaml
│   ├── prometheus.yaml
│   ├── compose.yaml
│   └── node-exporter-dashboard.json
├── .github/
│   └── workflows/
│       └── deploy.yaml
├── .gitignore
└── README.md
```

The repository separates infrastructure provisioning,
configuration management and application source code
into dedicated directories.

The Ansible inventory is generated by Terraform.
Generated inventory files, Terraform state files,
credentials and SSH private keys are excluded from
version control.


## 8. Deployment Workflow

![deployment-workflow](assets/diagrams/deployment-workflow.svg)

### Deployment Phases

| Phase | Description |
|---|---|
| Infrastructure | Provision AWS resources using Terraform |
| Configuration | Configure managed servers using Ansible |
| Application | Build, push and deploy the Docker image |
| Monitoring | Deploy Node Exporter, Prometheus and Grafana |
| Domain | Configure ORBIT and RADAR through Cloudflare |
| Verification | Validate application and monitoring services |

### Step-by-step deployment guide

The following steps reproduce the implemented deployment. AWS provisioning incurs charges. Review the plan before applying, and retain the remote state bucket. Use authorised AWS credentials on the laptop.

**1. Provision infrastructure — laptop, `terraform/`**

```bash
terraform init
terraform validate
terraform plan -var="enable_nat_gateway=true" -out=test-b.tfplan
terraform apply test-b.tfplan
terraform plan -var="enable_nat_gateway=true"
```

The final plan should report no changes. Do not apply a plan containing unexpected replacements. Keep saved plans out of Git.

**2. Prepare the Controller — laptop, then Controller**

From the laptop, open an SSM session:

```bash
aws ssm start-session --target "$(terraform output -raw controller_id)" --region ap-southeast-1
```

On the Controller, switch to the Ubuntu user and prepare Ansible:

```bash
sudo -iu ubuntu
sudo apt update
sudo apt install -y git python3-venv
python3 -m venv ~/.venv/ansible
source ~/.venv/ansible/bin/activate
python -m pip install "ansible-core>=2.20,<2.21"
git clone -b terraform-infrastructure https://github.com/john1589/devops-bootcamp-project.git
cd devops-bootcamp-project/ansible
ansible-galaxy role install -r requirements.yml
ansible-galaxy collection install -r requirements.yml
```

The development branch was used during deployment. After the final merge, the main branch contains the submitted configuration. Keep the Ansible virtual environment active.

**3. Configure SSH and inventory — Controller and managed servers**

Generate the dedicated key on the Controller only:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/devops-ansible-key -C devops-controller
```

Copy only the public key into the Ubuntu user's `~/.ssh/authorized_keys` on both managed servers through separate SSM sessions. Preserve existing keys and set directory permissions to 700 and authorised key permissions to 600. Verify each server's SSH host fingerprint through SSM before accepting its host key on the Controller.

Transfer the Terraform-generated `ansible/inventory.ini` from the laptop to the Controller's Ansible directory. Do not commit it or the private key. Verify connectivity:

```bash
ansible all --list-hosts
ansible all -m ping
```

**4. Install Docker — Controller, `ansible/`**

```bash
ansible-playbook playbook-docker.yaml
ansible all -b -a "docker --version"
ansible all -b -a "docker compose version"
ansible-playbook playbook-docker.yaml
```

The second Docker playbook run reported `changed=0` on both hosts.

**5. Build and push the application — laptop**

The application was cloned from [Infratify/ship](https://github.com/Infratify/ship) and customised as Horizon Rocket. Its multi-stage Dockerfile builds the frontend and serves it using Nginx.

From `terraform/` on the laptop:

```bash
ECR_URL=$(terraform output -raw ecr_repository_url)
ECR_REGISTRY="${ECR_URL%%/*}"
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin "$ECR_REGISTRY"
cd ../app
docker build -t "$ECR_URL:v1.0.0" .
docker push "$ECR_URL:v1.0.0"
```

**6. Deploy the application — Controller, `ansible/`**

```bash
ansible-playbook playbook-app.yaml
ansible web -b -a "docker ps"
ansible web -a "curl -I http://localhost"
```

The playbook installs AWS CLI v2 when needed, authenticates using the Web Server IAM role, pulls the private ECR image and starts `devops-ship` on port 80. The HTTP check expects status 200. The second execution did not recreate the container; ECR reauthentication reported one change.

**7. Deploy monitoring — Controller, `ansible/`**

```bash
ansible-playbook playbook-exporter.yaml
ansible web -a "systemctl is-active node_exporter"
ansible-playbook playbook-stack.yaml
ansible monitoring -b -a "docker ps"
ansible monitoring -a "curl -s http://localhost:9090/api/v1/targets"
```

Both Prometheus targets must be UP. For initial Grafana configuration, use SSM port forwarding from the laptop (in `terraform/`) to the Monitoring Server on port 3000:

```bash
aws ssm start-session --target "$(terraform output -raw monitoring_server_id)" --region ap-southeast-1 --document-name AWS-StartPortForwardingSession --parameters '{"portNumber":["3000"],"localPortNumber":["3000"]}'
```

Open `http://localhost:3000` while the session is active. Add a Prometheus data source with URL `http://prometheus:9090`, import Node Exporter Full (dashboard ID 1860), and verify CPU, RAM and disk metrics for `10.0.0.5:9100`. Change the initial Grafana password and keep credentials private. Export the dashboard as JSON.

**8. Configure Cloudflare — browser and Monitoring Server**

Create the ORBIT A record pointing to the Web Server Elastic IP. Verify HTTP with DNS only, then enable the proxy and deploy a hostname-specific Flexible SSL configuration rule for ORBIT. Create `radar-tunnel`, install cloudflared as a service on the Monitoring Server using the Cloudflare dashboard instructions, and add a published application route for RADAR pointing to `http://localhost:3000`. Keep the tunnel token private.

**9. Verify public access — laptop**

```bash
curl -I https://orbit.hazwantech.my
curl -I https://radar.hazwantech.my
```

ORBIT returned HTTP 200 and RADAR returned HTTP 302 to the Grafana login page. Log in to RADAR and verify the live dashboard. Keep the services running until assessment is complete.


## 9. Monitoring Stack - RADAR

The monitoring stack is designed to collect and visualise
system metrics from the Web Server.

![monitoring-architecture](assets/diagrams/monitoring-architecture.svg)

### Monitoring Components

| Component | Host | Port | Purpose |
|---|---|---|---|
| Node Exporter | 10.0.0.5 | 9100 | System metrics |
| Prometheus | 10.0.0.136 | 9090 | Metrics collection |
| Grafana | 10.0.0.136 | 3000 | Metrics visualisation |

### Monitoring Configuration

- Prometheus scrape interval: 15 seconds.
- Node Exporter installed using an Ansible Galaxy role.
- Prometheus and Grafana deployed using Docker Compose.
- Prometheus configuration provided through a bind mount.
- Grafana data persisted using the grafana-data named volume.
- CPU, memory and disk utilisation displayed in Grafana.
- Monitoring ports are not exposed directly to the internet.

**Status:** Deployed and verified. Both Prometheus targets are UP, with a 15-second scrape interval and no reported scrape errors. The Grafana dashboard displays Web Server CPU, memory and disk metrics. The exported dashboard is available at `ansible/node-exporter-dashboard.json`.

## 10. Domain and Cloudflare Configuration

The project uses two dedicated subdomains under
hazwantech.my.

| Service | ORBIT | RADAR |
|---|---|---|
| Hostname | orbit.hazwantech.my | radar.hazwantech.my |
| Application | Horizon Rocket | Grafana |
| DNS Record | A | CNAME via Tunnel |
| Connection | Elastic IP | Cloudflare Tunnel |
| Origin Port | 80 | 3000 |
| Subnet | Public | Private |

### 10.1 ORBIT - Application Access

- DNS A record points to the Web Server Elastic IP.
- Cloudflare proxy enabled after connectivity verification.
- Flexible SSL/TLS configured using the `ORBIT Flexible SSL` hostname-specific rule; the global domain SSL setting was retained.
- Nginx serves the containerised application over HTTP.

### 10.2 RADAR - Monitoring Access

- Tunnel name: radar-tunnel.
- Connector: cloudflared.
- Connector host: Monitoring Server.
- Origin service: http://localhost:3000.
- Outbound connectivity provided through the NAT Gateway.
- No public IP required on the Monitoring Server.
- No public inbound monitoring ports required.

### 10.3 Security Considerations

- SSH access is restricted to the VPC.
- SSH private keys remain on the Ansible Controller.
- AWS access is managed using IAM roles.
- Credentials and Cloudflare tunnel tokens are excluded
  from version control.
- Flexible SSL/TLS encrypts browser-to-Cloudflare traffic
  but not the HTTP connection to the web origin.
- Grafana authentication is enabled; credentials are provided privately to the assessor.

**Status:** Both domains were verified over HTTPS on 9 December 2026. The RADAR tunnel was Healthy and Grafana was accessible after configuring its published application route.


## 11. Testing and Verification

### 11.1 Infrastructure Verification

| Test | Status |
|---|---|
| Terraform configuration validation | Passed |
| S3 remote backend | Verified |
| S3 state locking | Verified |
| VPC and subnet deployment | Passed |
| Route tables and Internet Gateway | Passed |
| Security group deployment | Passed |
| EC2 and NAT Gateway deployment | Passed |
| Final Terraform plan | No changes |
| SSM registration | Three instances online |

### 11.2 Application and Configuration Validation

| Test | Status |
|---|---|
| Local Docker image build | Passed |
| Local application browser test | Passed |
| Ansible playbook syntax validation | Passed |
| ECR image push and pull | Passed — v1.0.0 |
| Ansible SSH connectivity | Passed — both managed hosts |
| Docker playbook repeat execution | Passed — changed=0 on both hosts |
| Application repeat execution | Passed — container unchanged; ECR login changed=1 |
| Monitoring stack repeat execution | Passed — changed=0, failed=0 |

### 11.3 Monitoring and Domain Validation

| Test | Status |
|---|---|
| Docker Compose configuration | Passed |
| Prometheus configuration validation | Passed |
| Cloudflare domain readiness | Passed |
| Prometheus target connectivity | Passed — 2/2 UP |
| Grafana dashboard verification | Passed — CPU, RAM and disk |
| Grafana dashboard export | Committed — 952da23 |
| ORBIT HTTPS verification | Passed — HTTP 200 |
| RADAR Tunnel verification | Passed — HTTP 302 to login; dashboard verified |

## 12. Project Evidence

The following screenshots document the implementation and verification performed during the project. Selected images are cropped or redacted to omit unrelated information. Initial deployment screenshots are labelled as such.

### 12.1 Infrastructure Provisioning

**S3 remote state object and lockfile versions / delete markers.**

![S3 remote state object and lockfile versions / delete markers.](assets/evidence/01-infrastructure/01-s3-state-lock-versions.png)

**S3 bucket versioning enabled.**

![S3 bucket versioning enabled.](assets/evidence/01-infrastructure/03-s3-bucket-versioning.png)

**S3 default encryption configuration.**

![S3 default encryption configuration.](assets/evidence/01-infrastructure/04-s3-bucket-encryption.png)

**Initial VPC resource map (Test A, before NAT deployment).**

![Initial VPC resource map (Test A, before NAT deployment).](assets/evidence/01-infrastructure/05-vpc-resource-map-initial.png)

**Public route table and Internet Gateway route (Test A).**

![Public route table and Internet Gateway route (Test A).](assets/evidence/01-infrastructure/06-public-route-table.png)

**Public security group inbound rules.**

![Public security group inbound rules.](assets/evidence/01-infrastructure/08-public-security-group.png)

**Private security group inbound rules.**

![Private security group inbound rules.](assets/evidence/01-infrastructure/09-private-security-group.png)

**Test B plan: 16 additions, no changes or destroys.**

![Test B plan: 16 additions, no changes or destroys.](assets/evidence/01-infrastructure/10-terraform-test-b-plan.png)

**Test B apply completion and NAT route creation.**

![Test B apply completion and NAT route creation.](assets/evidence/01-infrastructure/11-terraform-test-b-apply.png)

**Three running instances; public IP assigned only to the web server.**

![Three running instances; public IP assigned only to the web server.](assets/evidence/01-infrastructure/12-ec2-instance-status.png)

### 12.2 Configuration Management and Application

**Ansible connectivity to both managed servers.**

![Ansible connectivity to both managed servers.](assets/evidence/02-configuration/01-ansible-connectivity.png)

**Docker Galaxy role execution and play recap.**

![Docker Galaxy role execution and play recap.](assets/evidence/02-configuration/02-docker-installation.png)

**Docker repeat execution: changed=0 on both servers.**

![Docker repeat execution: changed=0 on both servers.](assets/evidence/02-configuration/04-docker-idempotency.png)

**Private ECR image push, tag v1.0.0 and digest.**

![Private ECR image push, tag v1.0.0 and digest.](assets/evidence/02-configuration/05-ecr-image-push.png)

**Ansible application deployment and successful verification task.**

![Ansible application deployment and successful verification task.](assets/evidence/02-configuration/06-application-deployment.png)

**Application repeat execution; ECR authentication changes, container remains unchanged.**

![Application repeat execution; ECR authentication changes, container remains unchanged.](assets/evidence/02-configuration/07-application-repeat-execution.png)

### 12.3 Monitoring and Observability

**Node Exporter installation and verification.**

![Node Exporter installation and verification.](assets/evidence/03-monitoring/01-node-exporter-installation.png)

**Monitoring deployment and running Prometheus / Grafana containers.**

![Monitoring deployment and running Prometheus / Grafana containers.](assets/evidence/03-monitoring/02-monitoring-stack-deployment.png)

**Monitoring stack repeat execution: ok=5, changed=0, unreachable=0, failed=0.**

![Monitoring stack repeat execution: ok=5, changed=0, unreachable=0, failed=0.](assets/evidence/03-monitoring/03-monitoring-idempotency.png)

**RADAR live dashboard: CPU, memory and disk utilisation, accessed through its domain.**

![RADAR live dashboard: CPU, memory and disk utilisation, accessed through its domain.](assets/evidence/03-monitoring/04-grafana-radar-live-dashboard.png)

### 12.4 Domain and Secure Access

**ORBIT application displayed in the browser.**

![ORBIT application displayed in the browser.](assets/evidence/04-domain/01-orbit-application.png)

**Cloudflare radar-tunnel Healthy with one published application.**

![Cloudflare radar-tunnel Healthy with one published application.](assets/evidence/04-domain/02-cloudflare-tunnel-healthy.png)

**HTTPS responses: ORBIT 200 and RADAR 302 to login.**

![HTTPS responses: ORBIT 200 and RADAR 302 to login.](assets/evidence/04-domain/02-final-https-verification.png)

### 12.5 Documentation CI/CD

**Initial GitHub Actions build and deploy succeeded; final run follows the merge.**

![Initial GitHub Actions build and deploy succeeded; final run follows the merge.](assets/evidence/05-documentation/02-github-actions-initial-success.png)

## 13. CI/CD Pipeline

GitHub Actions publishes the project README to GitHub Pages using `.github/workflows/deploy.yaml`. The workflow runs on pushes to `main` and supports manual execution. The build job prepares `site/index.md` from the README, builds the Jekyll site and uploads the Pages artifact. The deploy job depends on the build job and publishes that artifact to GitHub Pages.

The initial workflow build and deployment were verified successfully. The final documentation deployment must be verified after merging the completed documentation and evidence into `main`. Application image build and ECR push were performed manually; the CI/CD workflow is for documentation publishing.

## 14. Project Status

The project follows a local-first development approach. AWS Test A verified the network foundation and remote backend. AWS Test B completed infrastructure provisioning, configuration management, application deployment, monitoring and public domain verification.

The final infrastructure plan reported no changes. The application and authenticated Grafana dashboard were live at the final integration checkpoint. Selected documentation evidence is included above; the final GitHub Pages publication remains to be verified. The monitoring stack repeat execution reported changed=0 and failed=0.

---

**Operation Horizon Rocket | HazwanTech**

Infrastructure as Code. Automation. Observability.
