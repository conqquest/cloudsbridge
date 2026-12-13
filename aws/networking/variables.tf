variable "aws_region" {
  description = "AWS region for deploying CloudBridge networking resources."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project identifier used in resource naming and tagging."
  type        = string
  default     = "cloudbridge"
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
}
