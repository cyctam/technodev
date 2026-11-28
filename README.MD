
# TechnoDev Platform & DevOps Infrastructure

An enterprise-grade, cloud-native e-commerce and real-time messaging platform featuring automated CI/CD pipelines, self-hosted GitHub Actions runners, containerized serverless microservices, and a high-performance frontend architecture.

---

## 🏗️ Architecture Overview

- **VPC Infrastructure:** Dedicated Virtual Private Cloud (`devops-vpc` at `210.0.0.0/16`) segmented into public and private subnets.
- **Compute & Automation:** Self-hosted EC2 runners (`t3.medium`) executing automated GitHub Actions pipelines alongside containerized AWS Lambda functions.
- **Database & Messaging:** Multi-AZ PostgreSQL RDS database instance paired with fully decoupled Amazon SQS queues (with dead-letter queue routing) and SNS notification topics.
- **API & Security Layer:** REST API endpoints (`/users`, `/orders`, `/products`) integrated with real-time WebSocket capabilities, secured via Amazon Cognito User Pools and custom authorizers.
- **Container Registry & Frontend:** Centralized Amazon ECR repositories managing service images, fronted by an AWS Amplify single-page application (SPA) dashboard styled with Tailwind CSS and DaisyUI.

---

## 📁 Project Structure

```text
.
├── .github/
│   └── workflows/
│       ├── test-runner.yaml
│       ├── ci.yaml
│       └── deploy.yaml
│
├── lambda/
│   ├── user-api/
│   ├── order-api/
│   ├── notification-worker/
│   └── websocket-api/
│
├── frontend/
│   └── index.html
│
├── terraform/
│
└── sql/
    └── schema.sql
```

### GitHub Actions Workflows

| Workflow | Description |
|---|---|
| `test-runner.yaml` | Runner verification workflows |
| `ci.yaml` | CI lint, build, and test pipelines |
| `deploy.yaml` | CD build, ECR push, and service deployment |

---

## Core Services & Microservices

| Service Name | Image Path | Memory / Timeout | Trigger / Protocol |
|---|---|---|---|
| user-api | `devops/user-api` | 512 MB / 30s | REST API (`/users`) |
| order-api | `devops/order-api` | 512 MB / 30s | REST API (`/orders`, `/products`) |
| notif-worker | `devops/notif-worker` | 256 MB / 60s | SQS (`devops-notifications-queue`) |
| websocket-api | `devops/websocket-api` | 512 MB / 30s | WebSocket API (`$connect`, `$disconnect`, `$default`, `sendMessage`) |

---

## Terraform Infrastructure Provisioning

The included `terraform/` directory provisions foundational infrastructure resources aligned with the project's service naming conventions.

### Infrastructure Components

- **Networking**
  - Dedicated VPC (`210.0.0.0/16`)
  - Public and private subnets
  - Internet Gateway
  - Custom route tables

- **Security**
  - Security groups for Lambda egress
  - RDS inbound isolation

- **Container Registry**
  - Amazon ECR repositories for microservice images

- **Messaging & Notifications**
  - Amazon SQS queues
  - Dead-Letter Queue (DLQ) with redrive policies
  - Amazon SNS notification topics

### Deployment Instructions

Navigate to the `terraform/` directory:

```bash
cd terraform
```

Create your Terraform variables configuration:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Initialize Terraform:

```bash
terraform init
```

Format Terraform configuration files:

```bash
terraform fmt -recursive
```

Validate the configuration:

```bash
terraform validate
```

Preview infrastructure changes:

```bash
terraform plan
```

Deploy the infrastructure to AWS:

```bash
terraform apply
```

> **Note:** Optional components such as NAT Gateways and RDS instances are disabled by default to optimize infrastructure costs. Adjust the corresponding flags in your local `terraform.tfvars` file according to your deployment requirements.

---

## CI/CD Pipeline

The project uses GitHub Actions to automate the software delivery lifecycle.

1. **Source:** Developers push code changes to the GitHub repository.
2. **CI:** GitHub Actions executes linting, building, and automated tests.
3. **Build:** Docker images are built for the microservices.
4. **Registry:** Container images are pushed to Amazon ECR.
5. **Deployment:** The deployment workflow updates the corresponding AWS services.

---

## AWS Infrastructure

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Network isolation and segmentation |
| Amazon EC2 | Self-hosted GitHub Actions runner |
| AWS Lambda | Serverless microservices |
| Amazon RDS | PostgreSQL relational database |
| Amazon SQS | Asynchronous message processing |
| Amazon SNS | Event notifications |
| Amazon ECR | Docker image registry |
| Amazon API Gateway | REST and WebSocket APIs |
| Amazon Cognito | Authentication and authorization |
| AWS Amplify | Frontend hosting and deployment |

---

## Project Highlights

- Infrastructure as Code (IaC) using Terraform.
- Automated CI/CD pipelines with GitHub Actions.
- Self-hosted GitHub Actions runner on Amazon EC2.
- Serverless microservices using AWS Lambda.
- Containerized application deployment using Docker and Amazon ECR.
- Event-driven architecture using Amazon SQS and SNS.
- Real-time communication using WebSocket API.
- PostgreSQL database integration with Amazon RDS.
- Responsive frontend built with Tailwind CSS and DaisyUI.

---

**Built with using AWS, Terraform, Docker, GitHub Actions, and modern web technologies.**
