terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.23"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_vpc" "default" {
  default = true
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-*-x86_64"]
  }
}

resource "aws_security_group" "host" {
  name_prefix = "hirepath-host-"
  description = "HirePath host for Session Manager"
  vpc_id      = data.aws_vpc.default.id

  tags = { Name = "hirepath-host" }
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.host.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_instance" "hirepath" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "m7i-flex.large"
  associate_public_ip_address = true
  iam_instance_profile        = "HirePathEC2Role"
  vpc_security_group_ids      = [aws_security_group.host.id]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 40
    encrypted             = true
    delete_on_termination = true
  }

  tags       = { Name = "hirepath-host" }
  depends_on = [aws_vpc_security_group_egress_rule.https]
}

output "instance_id" {
  value = aws_instance.hirepath.id
}
