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

variable "address_space" {
  type = list(string)
}

variable "tags" {
  type = map(string)
}

variable "subnet_prefixes" {
  description = "Address range per subnet"
  type        = map(string)
}