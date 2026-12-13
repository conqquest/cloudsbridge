variable "project_name" {
  description = "Project identifier used in resource naming and tagging."
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR block for the public subnet."
  type        = string

  validation {
    condition     = can(cidrhost(var.public_subnet_cidr, 0))
    error_message = "public_subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR block for the private subnet."
  type        = string

  validation {
    condition     = can(cidrhost(var.private_subnet_cidr, 0))
    error_message = "private_subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zone" {
  description = "AWS availability zone for the public and private subnets."
  type        = string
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
  description = "Configurable IPv4 ingress rules for the public security group. Unrestricted 0.0.0.0/0 all-protocol or SSH/DB rules are rejected."
  type = map(object({
    description = string
    from_port   = number
    to_port     = number
    ip_protocol = string
    cidr_ipv4   = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in values(var.public_ingress_rules) : !(
        r.cidr_ipv4 == "0.0.0.0/0" && (
          r.ip_protocol == "-1" ||
          (r.from_port <= 22 && r.to_port >= 22) ||
          (r.from_port <= 3389 && r.to_port >= 3389) ||
          (r.from_port <= 3306 && r.to_port >= 3306) ||
          (r.from_port <= 5432 && r.to_port >= 5432)
        )
      )
    ])
    error_message = "Unrestricted 0.0.0.0/0 ingress for all protocols, SSH (22), RDP (3389), MySQL (3306), or PostgreSQL (5432) is prohibited."
  }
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
  description = "Configurable IPv4 ingress rules for the private security group. Public 0.0.0.0/0 ingress is prohibited."
  type = map(object({
    description = string
    from_port   = number
    to_port     = number
    ip_protocol = string
    cidr_ipv4   = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in values(var.private_ingress_rules) : r.cidr_ipv4 != "0.0.0.0/0"
    ])
    error_message = "Private security group ingress rules must not allow 0.0.0.0/0."
  }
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
  description = "Additional tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}
