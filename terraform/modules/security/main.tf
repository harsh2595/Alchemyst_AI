resource "aws_security_group" "api" {
  name        = "${var.name_prefix}-api-gateway-sg"
  description = "Public API gateway and SSH bastion"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-api-gateway-sg"
  })
}

resource "aws_security_group" "caller" {
  name        = "${var.name_prefix}-caller-worker-sg"
  description = "Private TypeScript caller worker and iii engine"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-caller-worker-sg"
  })
}

resource "aws_security_group" "inference" {
  name        = "${var.name_prefix}-inference-worker-sg"
  description = "Private Python inference worker"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-inference-worker-sg"
  })
}

resource "aws_security_group_rule" "api_http_in" {
  type              = "ingress"
  security_group_id = aws_security_group.api.id
  protocol          = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_blocks       = [var.allowed_http_cidr]
  description       = "Public JSON API"
}

resource "aws_security_group_rule" "api_ssh_in" {
  type              = "ingress"
  security_group_id = aws_security_group.api.id
  protocol          = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_blocks       = [var.allowed_ssh_cidr]
  description       = "SSH bastion access"
}

resource "aws_security_group_rule" "caller_ssh_from_api" {
  type                     = "ingress"
  security_group_id        = aws_security_group.caller.id
  protocol                 = "tcp"
  from_port                = 22
  to_port                  = 22
  source_security_group_id = aws_security_group.api.id
  description              = "SSH from bastion"
}

resource "aws_security_group_rule" "caller_http_from_api" {
  type                     = "ingress"
  security_group_id        = aws_security_group.caller.id
  protocol                 = "tcp"
  from_port                = 3111
  to_port                  = 3111
  source_security_group_id = aws_security_group.api.id
  description              = "Private HTTP from API gateway"
}

resource "aws_security_group_rule" "caller_engine_from_inference" {
  type                     = "ingress"
  security_group_id        = aws_security_group.caller.id
  protocol                 = "tcp"
  from_port                = 49134
  to_port                  = 49134
  source_security_group_id = aws_security_group.inference.id
  description              = "Private iii RPC bridge from inference worker"
}

resource "aws_security_group_rule" "caller_engine_self" {
  type              = "ingress"
  security_group_id = aws_security_group.caller.id
  protocol          = "tcp"
  from_port         = 49134
  to_port           = 49134
  self              = true
  description       = "Local caller worker to iii engine"
}

resource "aws_security_group_rule" "inference_ssh_from_api" {
  type                     = "ingress"
  security_group_id        = aws_security_group.inference.id
  protocol                 = "tcp"
  from_port                = 22
  to_port                  = 22
  source_security_group_id = aws_security_group.api.id
  description              = "SSH from bastion"
}

resource "aws_security_group_rule" "api_egress_all" {
  type              = "egress"
  security_group_id = aws_security_group.api.id
  protocol          = "-1"
  from_port         = 0
  to_port           = 0
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "All outbound"
}

resource "aws_security_group_rule" "caller_egress_all" {
  type              = "egress"
  security_group_id = aws_security_group.caller.id
  protocol          = "-1"
  from_port         = 0
  to_port           = 0
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "All outbound"
}

resource "aws_security_group_rule" "inference_egress_all" {
  type              = "egress"
  security_group_id = aws_security_group.inference.id
  protocol          = "-1"
  from_port         = 0
  to_port           = 0
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "All outbound"
}
