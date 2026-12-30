variable "project" {
  default = "amanah"
}

variable "env" {
  default = "prod"
}

variable "subscription_id" {
  description = "Azure Subscription Id"
  type        = string
  sensitive   = true
}

variable "location" {
  default = "UK South"
  type    = string
}

variable "admin_ip" {
  type      = string
  sensitive = true
}

variable "smtp_password" {
  type      = string
  sensitive = true
}