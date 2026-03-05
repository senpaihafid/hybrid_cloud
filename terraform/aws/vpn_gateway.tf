# VPN Gateway Instance in AWS
resource "aws_security_group" "vpn_sg" {
  name        = "vpn-gateway-sg"
  description = "Security group for WireGuard VPN Gateway"
  vpc_id      = aws_vpc.hybrid_cloud_vpc.id

  # Allow WireGuard UDP traffic
  ingress {
    from_port   = 51820
    to_port     = 51820
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"] # Can be restricted if the DuckDNS IP is known
  }

  # Allow SSH for administration
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "PFE-VPN-SG"
  }
}

# Find appropriate Ubuntu AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["099720109477"] # Canonical
}

# The VPN Gateway EC2 Instance
resource "aws_instance" "vpn_gateway" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  
  # Ensure it is placed in the public subnet
  # subnet_id     = aws_subnet.public_subnet.id
  
  vpc_security_group_ids = [aws_security_group.vpn_sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "PFE-VPN-Gateway"
    Role = "WireGuard"
  }
}

# Generate the WireGuard configuration from a template
resource "local_file" "wireguard_config" {
  content = templatefile("${path.module}/templates/wireguard.conf.tpl", {
    aws_public_ip   = aws_instance.vpn_gateway.public_ip
    duckdns_domain  = var.duckdns_domain
    aws_private_key = var.wg_aws_private_key
    home_public_key = var.wg_home_public_key
  })
  filename = "${path.module}/../../output/wireguard_aws.conf"
}
