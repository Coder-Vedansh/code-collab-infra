# Main Terraform configuration for Code-collab

provider "aws" {
  region = var.aws_region
}

# 1. Frontend - S3 Bucket for static hosting
resource "aws_s3_bucket" "frontend_bucket" {
  bucket = "code-collab-frontend-${var.environment}"
}

resource "aws_s3_bucket_website_configuration" "frontend_config" {
  bucket = aws_s3_bucket.frontend_bucket.id
  index_document { suffix = "index.html" }
}

# 2. CDN - CloudFront
resource "aws_cloudfront_distribution" "frontend_cdn" {
  # ... detailed standard CloudFront config for S3 origin ...
  enabled             = true
  is_ipv6_enabled    = true
  default_root_object = "index.html"

  origin {
    domain_name = aws_s3_bucket.frontend_bucket.bucket_regional_domain_name
    origin_id   = "S3-Frontend"
    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
    }
  }
  # Additional cache behaviors, SSL, etc.
  restrictions { geo_restriction { restriction_type = "none" } }
  viewer_certificate { cloudfront_default_certificate = true }
}

# 3. Backend - ECS Cluster and Fargate Service
resource "aws_ecs_cluster" "main_cluster" {
  name = "code-collab-cluster-${var.environment}"
}

resource "aws_ecs_task_definition" "api_task" {
  family                   = "code-collab-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"

  container_definitions = jsonencode([
    {
      name  = "api"
      image = "${var.ecr_repository_url}:latest"
      portMappings = [{ containerPort = 5000, hostPort = 5000 }]
      environment = [
        { name = "NODE_ENV", value = "production" },
        { name = "MONGODB_URI", value = var.mongodb_uri }
      ]
    }
  ])
}

resource "aws_ecs_service" "api_service" {
  name            = "code-collab-api"
  cluster         = aws_ecs_cluster.main_cluster.id
  task_definition = aws_ecs_task_definition.api_task.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnets
    security_groups  = [aws_security_group.api_sg.id]
    assign_public_ip = false
  }
}

# 4. Networking - ALB
resource "aws_lb" "api_alb" {
  name               = "code-collab-alb-${var.environment}"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = var.public_subnets
}
