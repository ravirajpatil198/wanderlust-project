variable "name" {
  type = string
}

variable "public_key" {
  type    = string
  default = null
}

variable "tags" {
  type = map(string)
}
