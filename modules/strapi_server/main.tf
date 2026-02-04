# 1. Generate the Private Key
resource "tls_private_key" "pk" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# 2. Create the AWS Key Pair
resource "aws_key_pair" "kp" {
  key_name   = var.key_name
  public_key = tls_private_key.pk.public_key_openssh
}

# 3. Save the PEM file locally (managed by Terraform)
resource "local_file" "ssh_key" {
  filename        = "${path.root}/${var.key_name}.pem"
  content         = tls_private_key.pk.private_key_pem
  file_permission = "0400"
}

# 4. Create Security Group to allow traffic
resource "aws_security_group" "strapi_sg" {
  name        = "strapi-allow-traffic"
  
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 1337
    to_port     = 1337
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

# 5. Provision the Instance
resource "aws_instance" "strapi" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.kp.key_name
  vpc_security_group_ids = [aws_security_group.strapi_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              sudo apt-get update -y
              curl -sL https://deb.nodesource.com/setup_18.x | sudo -E bash -
              sudo apt-get install -y nodejs
              mkdir -p /home/ubuntu/strapi-app
              cd /home/ubuntu/strapi-app
              npx create-strapi-app@latest . --quickstart --no-run
              npm run build
              npm run start
              EOF

  tags = { Name = "StrapiServer" }
}