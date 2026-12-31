variable "name_suffix" {
  type = string
}

variable "location" {
  default = "UK South"
  type    = string
}

variable "resource_group_name" {
  type = string
}

variable "admin_ip" {
  type      = string
  sensitive = true
}

variable "tags" {
  type = map(string)
}

variable "subnet_id" {
  description = "Address range per subnet"
  type        = map(string)
}