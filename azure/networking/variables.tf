variable "subscription_id" {
  description = "Azure subscription ID. Leave null to read from ARM_SUBSCRIPTION_ID environment variable."
  type        = string
  default     = null
}

variable "azure_location" {
  description = "Azure region for deploying CloudBridge networking resources."
  type        = string
  default     = "centralindia"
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

variable "vnet_cidr" {
  description = "IPv4 CIDR block for the Azure Virtual Network."
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR block for the public subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR block for the private subnet."
  type        = string
  default     = "10.10.2.0/24"
}

variable "app_port" {
  description = "Application port permitted between the public subnet and private subnet NSGs."
  type        = number
  default     = 8080
}

variable "public_ingress_rules" {
  description = "Configurable inbound NSG rules for the public subnet NSG."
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
  description = "Configurable inbound NSG rules for the private subnet NSG."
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
  description = "Additional tags applied to Azure networking resources."
  type        = map(string)
  default     = {}
}
