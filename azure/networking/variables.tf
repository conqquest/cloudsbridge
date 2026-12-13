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
