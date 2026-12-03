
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


| ORBIT - Application | https://orbit.hazwantech.my | Pending deployment |
| RADAR - Monitoring | https://radar.hazwantech.my | Pending deployment |
| GitHub Repository | https://github.com/john1589/devops-bootcamp-project | Available |
| GitHub Pages | Pending configuration | Pending |


## 4. Infrastructure Architecture

The following diagram represents the target infrastructure
architecture for Operation Horizon Rocket.

```mermaid
flowchart TD
    User[Internet Users]
    CF[Cloudflare DNS and Tunnel]
    Admin[Administrator Laptop]
    SSM[AWS Systems Manager]

    User --> CF
    Admin --> SSM

    subgraph AWS["AWS - ap-southeast-1"]
        IGW[Internet Gateway]

        subgraph VPC["VPC - 10.0.0.0/24"]

            subgraph PUB["Public Subnet - 10.0.0.0/25"]
                WEB["Web Server - 10.0.0.5<br/>Docker Application<br/>Node Exporter"]
                NAT[NAT Gateway]
            end

            subgraph PRI["Private Subnet - 10.0.0.128/25"]
                CTRL["Ansible Controller<br/>10.0.0.135"]
                MON["Monitoring Server - 10.0.0.136<br/>Prometheus and Grafana<br/>Cloudflared"]
            end

            CTRL -->|SSH 22| WEB
            CTRL -->|SSH 22| MON
            MON -->|Scrape TCP 9100| WEB
            CTRL --> NAT
            MON --> NAT
        end

        S3[S3 Terraform State]
        ECR[Private ECR Repository]

        NAT --> IGW
        IGW --> WEB
        WEB -->|Pull Docker Image| ECR
    end

    CF -->|ORBIT - Elastic IP and HTTP 80| IGW
    MON -.->|Outbound Cloudflare Tunnel - RADAR| CF
    SSM --> CTRL
    Admin -->|Terraform Backend| S3
```

### Architecture Summary

- The Web Server is located in the public subnet and uses an Elastic IP.
- The Ansible Controller and Monitoring Server are located in the private subnet.
- AWS Systems Manager provides remote administration without exposing public SSH.
- Ansible manages the target servers through private IP addresses.
- Prometheus collects system metrics from the Web Server on TCP port 9100.
- Cloudflare Tunnel provides access to Grafana without exposing the Monitoring Server directly to the internet.
- Amazon S3 stores Terraform remote state.
- Amazon ECR stores the application container image.

**Deployment status:** Target architecture prepared.
Full cloud integration remains pending AWS Test B.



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
| Monitoring Server | t3.small | 10.0.0.136 | Private | Cloudflare Tunnel |

All three instances use Ubuntu 24.04 LTS.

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
- Native S3 state locking enabled.

### 6.5 Identity and Access Management

AWS IAM roles and instance profiles provide permissions
to EC2 instances without storing static AWS credentials
on the servers.

- Controller and Monitoring: Systems Manager access.
- Web Server: Systems Manager and ECR image pull access.

### 6.6 Infrastructure Status

The network foundation and S3 remote backend have been
verified during AWS Test A.

EC2, NAT Gateway, IAM and ECR configurations have been
prepared locally. Full deployment and integration testing
remain pending AWS Test B.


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
│   └── compose.yaml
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

```mermaid
flowchart TD
    A[Terraform Provisioning]
    B[Generate Ansible Inventory]
    C[Configure SSH Access]
    D[Install Docker using Ansible]
    E[Build and Push Image to ECR]
    F[Deploy Application Container]
    G[Install Node Exporter]
    H[Deploy Monitoring Stack]
    I[Configure Cloudflare DNS and Tunnel]
    J[Verify Application and Monitoring]

    A --> B --> C --> D --> E
    E --> F --> G --> H --> I --> J
```

### Deployment Phases

| Phase | Description |
|---|---|
| Infrastructure | Provision AWS resources using Terraform |
| Configuration | Configure managed servers using Ansible |
| Application | Build, push and deploy the Docker image |
| Monitoring | Deploy Node Exporter, Prometheus and Grafana |
| Domain | Configure ORBIT and RADAR through Cloudflare |
| Verification | Validate application and monitoring services |

Full deployment remains pending AWS Test B approval.


## 9. Monitoring Stack - RADAR

The monitoring stack is designed to collect and visualise
system metrics from the Web Server.

```mermaid
flowchart LR
    A["Web Server<br/>Node Exporter"] -->|System Metrics| B[Prometheus]
    B -->|Data Source| C[Grafana]
    C --> D[Cloudflare Tunnel]
    D --> E[RADAR Dashboard]
```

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

**Status:** Configuration validated locally.
Live metrics, Grafana dashboard and dashboard export
remain pending AWS Test B.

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
- Flexible SSL/TLS configured according to project requirements.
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
- Grafana authentication must be configured before
  publishing the monitoring dashboard.

**Status:** Domain and DNS readiness reviewed.
Live DNS records, SSL/TLS changes and tunnel deployment
remain pending AWS Test B.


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
| EC2 and NAT Gateway deployment | Pending AWS Test B |

### 11.2 Application and Configuration Validation

| Test | Status |
|---|---|
| Local Docker image build | Passed |
| Local application browser test | Passed |
| Ansible playbook syntax validation | Passed |
| ECR image push and pull | Pending |
| Ansible SSH connectivity | Pending |
| Ansible idempotency | Pending |

### 11.3 Monitoring and Domain Validation

| Test | Status |
|---|---|
| Docker Compose configuration | Passed |
| Prometheus configuration validation | Passed |
| Cloudflare domain readiness | Reviewed |
| Prometheus target connectivity | Pending |
| Grafana dashboard verification | Pending |
| Grafana dashboard export | Pending |
| ORBIT HTTPS verification | Pending |
| RADAR Tunnel verification | Pending |

## 12. Project Evidence

Deployment screenshots and verification results
will be added upon completion of cloud integration.

Evidence will include:

- AWS infrastructure and network resources.
- Terraform remote state and locking.
- Ansible deployment results.
- Amazon ECR container image.
- Running Horizon Rocket application.
- Prometheus target status.
- Grafana CPU, memory and disk dashboards.
- Cloudflare DNS and Tunnel configuration.
- GitHub Actions workflow execution.
- Published GitHub Pages documentation.

## 13. CI/CD Pipeline

GitHub Actions will be used to automate the
deployment of project documentation to GitHub Pages.

The workflow configuration and verification results
will be documented after implementation.

## 14. Project Status

The project follows a local-first development approach
to validate infrastructure and configuration code before
full cloud deployment.

AWS Test A has been completed successfully.

AWS Test B will cover full infrastructure deployment,
application integration, monitoring and domain verification.

---

**Operation Horizon Rocket | HazwanTech**

Infrastructure as Code. Automation. Observability.