variable "aws_region" {
  default = "us-east-1"
}

variable "environment" {
  default = "production"
}

variable "ecr_repository_url" {
  description = "URL of the ECR repository for the API image"
}

variable "mongodb_uri" {
  description = "Connection string for MongoDB Atlas"
  sensitive   = true
}

variable "public_subnets" {
  type = list(string)
}

variable "private_subnets" {
  type = list(string)
}
