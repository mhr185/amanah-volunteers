locals {
  name_suffix = "${var.project}-${var.env}"
  tags = {
    environment = var.env
    owner       = "Hamzah"
    project     = var.project
  }
}
