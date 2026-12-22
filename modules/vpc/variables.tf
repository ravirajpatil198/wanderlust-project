variable "name" {
  type        = string
  description = "Name of the VPC."
}

variable "cidr" {
  type        = string
  description = "CIDR block for the VPC."
}

variable "azs" {
  type        = list(string)
  description = "Availability zones used by the subnets."
}

variable "private_subnets" {
  type        = list(string)
  description = "CIDR blocks for private subnets."
}

variable "public_subnets" {
  type        = list(string)
  description = "CIDR blocks for public subnets."
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Create NAT gateways for private subnet internet access."
  default     = false
}

variable "single_nat_gateway" {
  type        = bool
  description = "Use a single NAT gateway."
  default     = false
}

variable "one_nat_gateway_per_az" {
  type        = bool
  description = "Use one NAT gateway per availability zone."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to the VPC resources."
  default     = {}
}