variable "project_name" {
  description = "Project identifier used in resource naming and tagging."
  type        = string
}

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
}

variable "location" {
  description = "Azure region for deploying the networking resources."
  type        = string
}

variable "vnet_cidr" {
  description = "IPv4 CIDR block for the Azure Virtual Network."
  type        = string

  validation {
    condition     = can(cidrhost(var.vnet_cidr, 0))
    error_message = "vnet_cidr must be a valid IPv4 CIDR block."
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

variable "app_port" {
  description = "Application port permitted between the public subnet and private subnet NSGs."
  type        = number
  default     = 8080
}

variable "public_ingress_rules" {
  description = "Configurable inbound NSG rules for the public subnet NSG. Unrestricted SSH/RDP/DB or wildcard public rules are rejected."
  type = map(object({
    priority                   = number
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    description                = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in values(var.public_ingress_rules) : !(
        contains(["*", "0.0.0.0/0", "Internet", "Any"], r.source_address_prefix) &&
        contains(["*", "22", "3389", "1433", "3306", "5432", "6379", "27017"], r.destination_port_range)
      )
    ])
    error_message = "Unrestricted public ingress for all ports, SSH (22), RDP (3389), or database ports is prohibited."
  }
}

variable "public_egress_rules" {
  description = "Configurable outbound NSG rules for the public subnet NSG."
  type = map(object({
    priority                   = number
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    description                = string
  }))
  default = {
    https_outbound = {
      priority                   = 110
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "Internet"
      description                = "Allow outbound HTTPS traffic from public tier"
    }
  }
}

variable "private_ingress_rules" {
  description = "Configurable inbound NSG rules for the private subnet NSG. Internet/0.0.0.0/0 sources are prohibited."
  type = map(object({
    priority                   = number
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    description                = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for r in values(var.private_ingress_rules) : !contains(["*", "0.0.0.0/0", "Internet", "Any"], r.source_address_prefix)
    ])
    error_message = "Private subnet NSG ingress rules must not allow Internet, *, Any, or 0.0.0.0/0."
  }
}

variable "private_egress_rules" {
  description = "Configurable outbound NSG rules for the private subnet NSG."
  type = map(object({
    priority                   = number
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    description                = string
  }))
  default = {}
}

variable "tags" {
  description = "Additional tags applied to Azure networking resources that support tags."
  type        = map(string)
  default     = {}
}
