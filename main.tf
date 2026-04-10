

# ========================================
# AWS Provider Configuration
# ========================================
variable "aws_access_key" {
  description = "AWS Access Key"
  type        = string
  sensitive   = true
}

variable "aws_secret_key" {
  description = "AWS Secret Key"
  type        = string
  sensitive   = true
}

provider "aws" {
  region     = "ap-south-1"
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
}

# ========================================
# VPC (Virtual Private Cloud)
# Main network container for all resources
# ========================================
resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "main_vpc"
  }
}

# ========================================
# Internet Gateway
# Allows VPC to communicate with the internet
# ========================================
resource "aws_internet_gateway" "main_igw" {
  vpc_id = aws_vpc.main_vpc.id
  tags = {
    Name = "main_igw"
  }
}

# ========================================
# Public Route Table
# Defines routing rules for public subnets
# ========================================
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main_vpc.id
  tags = {
    Name = "public_rt"
  }

  # Route all internet traffic through IGW
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main_igw.id
  }

  # Route all IPv6 traffic through IGW
  route {
    ipv6_cidr_block = "::/0"
    gateway_id      = aws_internet_gateway.main_igw.id
  }
}

# ========================================
# Public Subnet 1
# Subnet in availability zone ap-south-1a
# ========================================
resource "aws_subnet" "public_subnet_1" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "ap-south-1a"
  tags = {
    Name = "public_subnet_1"
  }
}

# ========================================
# Route Table Association
# Connects public subnet to public route table
# ========================================
resource "aws_route_table_association" "public_subnet_1_assoc" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_security_group" "allow_web" {
  name        = "allow_web_traffic"
  description = "Allow HTTP and HTTPS traffic with ssh access"
  vpc_id      = aws_vpc.main_vpc.id

  # Allow HTTP
  ingress {
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
    description      = "Allow HTTP from anywhere"
  }

  # Allow HTTPS
  ingress {
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
    description      = "Allow HTTPS from anywhere"
  }

  # Allow SSH
  ingress {
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
    description      = "Allow SSH from anywhere"
  }

  # Allow all outbound traffic
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
    description      = "Allow all outbound traffic"
  }
}

# ========================================
# Network Interface
# Primary network interface for web server
# ========================================
resource "aws_network_interface" "web_service_nic" {
  subnet_id       = aws_subnet.public_subnet_1.id
  security_groups = [aws_security_group.allow_web.id]
}

# ========================================
# Elastic IP
# Static public IP for web server
# ========================================
resource "aws_eip" "web_eip" {
  instance   = aws_instance.ubuntu_server.id
  domain     = "vpc"
  depends_on = [aws_internet_gateway.main_igw]
  tags = {
    Name = "web-eip"
  }
}
# ========================================
# EC2 Instance
# Ubuntu server with Apache web server
# ========================================
resource "aws_instance" "ubuntu_server" {
  ami                    = "ami-05d2d839d4f73aafb"
  instance_type          = "t3.micro"
  availability_zone      = "ap-south-1a"
  key_name               = "main-key"
  subnet_id              = aws_subnet.public_subnet_1.id
  vpc_security_group_ids = [aws_security_group.allow_web.id]

  # Assign public IP automatically
  associate_public_ip_address = true

  # Install and start Apache web server
  user_data = <<-EOF
              #!/bin/bash
              sudo apt update -y
              sudo apt install apache2 -y
              sudo systemctl start apache2
              sudo systemctl enable apache2
              sudo bash -c 'echo "<h1>Welcome to Terraform Web Server</h1>" > /var/www/html/index.html'
              EOF

  tags = {
    Name = "ubuntu-web-server"
  }

  depends_on = [aws_internet_gateway.main_igw]
}