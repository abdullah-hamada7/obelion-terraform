# LocalStack doesn't have real AMI data, so we use a dummy AMI ID
# In production, you would use a data source to query for the latest Ubuntu AMI
locals {
  ubuntu_ami_id = "ami-12345" # Dummy AMI ID for LocalStack
}


resource "aws_security_group" "frontend" {
  name        = "obelion-frontend-sg"
  description = "Allow HTTP, HTTPS and SSH"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 3001
    to_port     = 3001
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "backend" {
  name        = "obelion-backend-sg"
  description = "Allow HTTP and SSH"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


resource "aws_instance" "frontend" {
  ami                    = local.ubuntu_ami_id
  instance_type          = "m5.large"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.frontend.id]
  key_name               = var.key_name
  # root_block_device removed for LocalStack compatibility
  tags = {
    Name = "obelion-frontend"
  }
  associate_public_ip_address = true
  user_data_replace_on_change = true
  metadata_options {
    http_tokens   = "optional"
    http_endpoint = "enabled"
  }
  timeouts {
    create = "2m"
  }
}

resource "aws_instance" "backend" {
  ami                    = local.ubuntu_ami_id
  instance_type          = "m5.large"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.backend.id]
  key_name               = var.key_name
  # root_block_device removed for LocalStack compatibility

  # --- ADD THIS BLOCK ---
  credit_specification {
    cpu_credits = "standard"
  }
  # ----------------------

  tags = {
    Name = "obelion-backend"
  }
  associate_public_ip_address = true
  user_data_replace_on_change = true
  metadata_options {
    http_tokens   = "optional"
    http_endpoint = "enabled"
  }
  timeouts {
    create = "2m"
  }
}
