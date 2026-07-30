variable "location" {
  description = "Azure region for the application infrastructure"
  type        = string
  default     = "canadacentral"
}

variable "resource_group_name" {
  description = "Application resource group name"
  type        = string
  default     = "amch0001-a12-rg"
}
