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

variable "availability_zone" {
  description = "AWS availability zone in the selected region for the public and private subnets."
  type        = string
  default     = "ap-south-1a"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the AWS VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR block for the private subnet."
  type        = string
  default     = "10.0.2.0/24"
}

variable "map_public_ip_on_launch" {
  description = "Whether instances launched into the public subnet automatically receive a public IPv4 address."
  type        = bool
  default     = false
}

variable "app_port" {
  description = "Application port permitted between the public tier and private tier security groups."
  type        = number
  default     = 8080
}

variable "public_ingress_rules" {
  description = "Configurable IPv4 ingress rules for the public security group."
  type = map(object({
    description = string
    from_port   = number
    to_port     = number
    ip_protocol = string
    cidr_ipv4   = string
  }))
  default = {}
}

variable "public_egress_rules" {
  description = "Configurable IPv4 egress rules for the public security group."
  type = map(object({
    description = string
    from_port   = number
    to_port     = number
    ip_protocol = string
    cidr_ipv4   = string
  }))
  default = {
    https_outbound = {
      description = "Allow outbound HTTPS traffic"
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
}

variable "private_ingress_rules" {
  description = "Configurable IPv4 ingress rules for the private security group."
  type = map(object({
    description = string
    from_port   = number
    to_port     = number
    ip_protocol = string
    cidr_ipv4   = string
  }))
  default = {}
}

variable "private_egress_rules" {
  description = "Configurable IPv4 egress rules for the private security group."
  type = map(object({
    description = string
    from_port   = number
    to_port     = number
    ip_protocol = string
    cidr_ipv4   = string
  }))
  default = {}
}

variable "tags" {
  description = "Additional tags applied to AWS networking resources."
  type        = map(string)
  default     = {}
}
