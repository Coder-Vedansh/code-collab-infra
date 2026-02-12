# Code-collab Infrastructure & Orchestration

This repository contains the Terraform templates for AWS infrastructure and the Docker Compose orchestration for local development.

## Infrastructure as Code
- **Terraform**: Located in `/infra`. Defines VPC, ECS, S3, and CloudFront.

## Local Orchestration
- **Docker Compose**: Run the entire stack locally with:
```bash
docker-compose up --build
```

## Data
- Local MongoDB data is stored in `/data/db`.
