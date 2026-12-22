output "key_name" {
  value = length(aws_key_pair.this) == 0 ? null : aws_key_pair.this[0].key_name
}
