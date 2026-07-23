variable "aws_region" {
  description = "AWS region where resources will be provisioned"
  default     = "ap-south-1"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  default     = "ami-085f9c64a9b75eed5"
}

variable "instance_type" {
  description = "Instance type for the EC2 instance"
<<<<<<< HEAD
  default     = "t2.large"
=======
  default     = "m7i-flex.large"
>>>>>>> 88cb6d8ebbbaf1d6f3cebfdf71de37bd227db053
}
