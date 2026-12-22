data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

locals {
  name = "${var.project_name}-${var.environment}"
  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

module "vpc" {
  source = "../../modules/vpc"

  name                   = local.name
  cidr                   = var.vpc_cidr
  azs                    = var.availability_zones
  private_subnets        = var.private_subnets
  public_subnets         = var.public_subnets
  enable_nat_gateway     = var.enable_nat_gateway
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = var.one_nat_gateway_per_az
  tags                   = local.common_tags
}

module "security_groups" {
  source = "../../modules/security_groups"

  name        = local.name
  vpc_id      = module.vpc.vpc_id
  ssh_cidr    = var.ssh_ingress_cidr
  app_port    = var.app_port
  common_tags = local.common_tags
}

module "key_pair" {
  source = "../../modules/key_pair"

  name       = "${local.name}-key"
  public_key = var.key_pair_public_key
  tags       = local.common_tags
}

module "alb" {
  source = "../../modules/alb"

  name              = local.name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  security_group_id = module.security_groups.alb_security_group_id
  app_port          = var.app_port
  tags              = local.common_tags
}

module "asg" {
  source = "../../modules/asg"

  name                = local.name
  ami_id              = data.aws_ssm_parameter.al2023_ami.value
  instance_type       = var.instance_type
  key_name            = module.key_pair.key_name
  private_subnet_ids  = module.vpc.private_subnet_ids
  security_group_id   = module.security_groups.ec2_security_group_id
  target_group_arns   = [module.alb.target_group_arn]
  min_size            = var.asg_min_size
  max_size            = var.asg_max_size
  desired_capacity    = var.asg_desired_capacity
  app_port            = var.app_port
  user_data           = var.user_data
  associate_public_ip = false
  root_volume_size    = var.root_volume_size
  tags                = local.common_tags
}