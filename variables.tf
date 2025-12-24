############## CREDENTIALS

variable "subscriptionid" {
  default = ""
}

variable "tenantid" {
  default = ""
}

variable "location" {
  type = string

}

variable "admin_username" {
  type = string

}

variable "admin_password" {
  description = "Senha do administrador da VM"
  type        = string
  sensitive   = true
}

variable "vm_size" {
  type = string

}

variable "github_token" {
  type      = string
  sensitive = true
}

variable "github_owner" {
  type = string
}
