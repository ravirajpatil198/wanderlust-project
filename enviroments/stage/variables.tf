variable "environment" {
  type = string

  validation {
    condition     = var.environment == "stage"
    error_message = "This environment root can only be used for stage."
  }
}

variable "project_name" {
  type    = string
  default = "wanderlust"
}

variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "aws_profile" {
  type    = string
  default = "terraform"
}

variable "vpc_cidr" {
  type = string
}

variable "availability_zones" {
  type = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "availability_zones must contain at least two zones."
  }
}

variable "private_subnets" {
  type = list(string)

  validation {
    condition     = length(var.private_subnets) >= 2
    error_message = "At least two private subnet CIDRs are required."
  }
}

variable "public_subnets" {
  type = list(string)

  validation {
    condition     = length(var.public_subnets) >= 2
    error_message = "At least two public subnet CIDRs are required."
  }
}

variable "enable_nat_gateway" {
  type    = bool
  default = true
}

variable "single_nat_gateway" {
  type    = bool
  default = true
}

variable "one_nat_gateway_per_az" {
  type    = bool
  default = false
}

variable "ssh_ingress_cidr" {
  type    = string
  default = null
}

variable "key_pair_public_key" {
  type    = string
  default = null
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "asg_min_size" {
  type    = number
  default = 2
}

variable "asg_max_size" {
  type    = number
  default = 4
}

variable "asg_desired_capacity" {
  type    = number
  default = 2
}

variable "root_volume_size" {
  type    = number
  default = 20
}

variable "user_data" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}