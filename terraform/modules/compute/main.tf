resource "aws_instance" "api_gateway" {
  ami                         = var.ami_id
  instance_type               = var.api_instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.api_security_group_id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-api-gateway"
    Role = "api-gateway"
  })
}

resource "aws_instance" "caller_worker" {
  ami                         = var.ami_id
  instance_type               = var.caller_instance_type
  subnet_id                   = var.private_subnet_id
  vpc_security_group_ids      = [var.caller_security_group_id]
  key_name                    = var.key_name
  associate_public_ip_address = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-caller-worker"
    Role = "caller-worker"
  })
}

resource "aws_instance" "inference_worker" {
  ami                         = var.ami_id
  instance_type               = var.inference_instance_type
  subnet_id                   = var.private_subnet_id
  vpc_security_group_ids      = [var.inference_security_group_id]
  key_name                    = var.key_name
  associate_public_ip_address = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-inference-worker"
    Role = "inference-worker"
  })
}
