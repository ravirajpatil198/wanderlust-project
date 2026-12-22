resource "aws_key_pair" "this" {
  count = var.public_key == null || trimspace(var.public_key) == "" ? 0 : 1

  key_name   = var.name
  public_key = var.public_key
  tags       = var.tags
}
