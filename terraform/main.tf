data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  az          = coalesce(var.availability_zone, data.aws_availability_zones.available.names[0])

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Assignment  = "alchemyst-devops-internship"
  }

  effective_key_name = var.create_key_pair ? aws_key_pair.generated[0].key_name : var.existing_key_name
}

resource "aws_key_pair" "generated" {
  count      = var.create_key_pair ? 1 : 0
  key_name   = "${local.name_prefix}-key"
  public_key = file(var.public_key_path)

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-key"
  })
}

module "network" {
  source = "./modules/network"

  name_prefix         = local.name_prefix
  availability_zone   = local.az
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  create_nat_gateway  = var.create_nat_gateway
  tags                = local.common_tags
}

module "security" {
  source = "./modules/security"

  name_prefix       = local.name_prefix
  vpc_id            = module.network.vpc_id
  allowed_http_cidr = var.allowed_http_cidr
  allowed_ssh_cidr  = var.allowed_ssh_cidr
  tags              = local.common_tags
}

module "compute" {
  source = "./modules/compute"

  name_prefix                 = local.name_prefix
  ami_id                      = data.aws_ami.ubuntu.id
  key_name                    = local.effective_key_name
  public_subnet_id            = module.network.public_subnet_id
  private_subnet_id           = module.network.private_subnet_id
  api_security_group_id       = module.security.api_security_group_id
  caller_security_group_id    = module.security.caller_security_group_id
  inference_security_group_id = module.security.inference_security_group_id
  api_instance_type           = var.api_instance_type
  caller_instance_type        = var.caller_instance_type
  inference_instance_type     = var.inference_instance_type
  root_volume_size            = var.root_volume_size
  tags                        = local.common_tags
}
