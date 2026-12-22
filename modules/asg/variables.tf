variable "name" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "key_name" {
  type    = string
  default = null
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "target_group_arns" {
  type = list(string)
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number
}

variable "desired_capacity" {
  type = number
}

variable "app_port" {
  type = number
}

variable "user_data" {
  type    = string
  default = ""
}

variable "associate_public_ip" {
  type    = bool
  default = false
}

variable "root_volume_size" {
  type = number
}

variable "tags" {
  type = map(string)
}