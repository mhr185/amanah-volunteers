variable "subscription_id" {
  description = "Azure Subscription Id"
  type        = string
  sensitive   = true
}

variable "location" {
  default = "UK South"
  type    = string
}

variable "project" {
  default = "amanah"
}

variable "env" {
  default = "shared"
}
