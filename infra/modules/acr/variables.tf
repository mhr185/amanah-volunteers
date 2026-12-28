variable "location" {
  default = "UK South"
  type    = string
}

variable "resource_group_name" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "container_reg_name" {
  type = string
}

variable "sku" {
  description = "Registry SKU: Basic, Standard or Premium"
  type        = string
  default     = "Standard"
}