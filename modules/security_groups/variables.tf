variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "ssh_cidr" {
  type    = string
  default = null
}

variable "app_port" {
  type = number
}

variable "tags" {
  type    = map(string)
  default = {}
}

