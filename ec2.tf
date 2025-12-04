resource "aws_key_pair" "my_key" {
  key_name   = "terra-key-ec2"
  public_key = file("terra-key-ec2.pub")
}

resource "aws_security_group" "my_security_group" {
  name        = "${var.env}-automate-sg"
  description = "This will add a Security Group"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH open"
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP open"
  }
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Flask app"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "all outbound"
  }

  tags = {
    Name = "${var.env}-automate-sg"
  }
}

resource "aws_instance" "my_instance" {
  for_each = tomap({
    new-automate-micro = "t3.micro"
  })

  depends_on = [
    aws_security_group.my_security_group,
    aws_key_pair.my_key
  ]

  key_name               = aws_key_pair.my_key.key_name
  subnet_id              = module.vpc.public_subnets[0]

  # ❗ Correct way for EC2 inside VPC
  vpc_security_group_ids = [aws_security_group.my_security_group.id]

  instance_type          = each.value
  ami                    = var.ec2_ami_id
  user_data              = file("install_nginx.sh")

  root_block_device {
    volume_size = var.env == "prod" ? 20 : var.ec2_default_root_storage_size
    volume_type = "gp3"
  }

  tags = {
    Name        = each.key
    Environment = var.env
  }
}
