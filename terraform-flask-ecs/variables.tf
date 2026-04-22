variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "flask-app"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

# ── Networking ────────────────────────────────────────────
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["ap-northeast-1a", "ap-northeast-1c"]
}

variable "public_subnets" {
  description = "CIDR blocks for public subnets (ALB + NAT Gateway)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnets" {
  description = "CIDR blocks for private subnets (ECS tasks)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

# ── App ───────────────────────────────────────────────────
variable "container_image" {
  description = "Full ECR image URI (e.g. 123456789.dkr.ecr.ap-northeast-1.amazonaws.com/flask-app:latest)"
  type        = string
}

variable "container_port" {
  description = "Port the Flask app listens on"
  type        = number
  default     = 8080
}

variable "container_cpu" {
  description = "CPU units for the task (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "container_memory" {
  description = "Memory in MB for the task"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of ECS tasks to run"
  type        = number
  default     = 2
}

variable "app_environment" {
  description = "Environment variables injected into the container"
  type        = map(string)
  default     = {}
}
