data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

data "aws_vpc" "default" {
  default = true
}

resource "aws_key_pair" "opsnest" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.public_key_path))

  tags = {
    Name = var.key_name
  }
}

resource "aws_security_group" "opsnest" {
  name        = "opsnest-sg"
  description = "OpsNest master/worker security group"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH (key-only authentication; password auth is disabled on the images)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP (Traefik ingress)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS (Traefik ingress)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Internal traffic between cluster nodes (k3s, Jenkins, kubelet)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "opsnest-sg"
  }
}

resource "aws_instance" "nodes" {
  for_each = toset(["master", "worker"])

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = each.key == "master" ? var.master_instance_type : var.instance_type
  key_name               = aws_key_pair.opsnest.key_name
  vpc_security_group_ids = [aws_security_group.opsnest.id]

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "opsnest-${each.key}"
    Role = each.key
  }
}

resource "aws_eip" "master" {
  domain   = "vpc"
  instance = aws_instance.nodes["master"].id

  tags = {
    Name = "opsnest-master-eip"
  }
}
