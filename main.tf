provider "aws" {
  region = var.aws_region
}

# 1. Security Group for Splunk Communication
resource "aws_security_group" "splunk_sg" {
  name        = "splunk-cluster-sg"
  description = "Allow Splunk Web, Management, Ingestion, and SSH"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Restrict to your IP in production
  }

  ingress {
    description = "Splunk Web UI"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Splunk Management & Search Head Peer Communication"
    from_port   = 8089
    to_port     = 8089
    protocol    = "tcp"
    self        = true
  }

  ingress {
    description = "Splunk Forwarder Data Receiving"
    from_port   = 9997
    to_port     = 9997
    protocol    = "tcp"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 2. Splunk Indexer
resource "aws_instance" "splunk_indexer" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.small"
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.splunk_sg.id]

  tags = { Name = "Splunk-Indexer" }

  user_data = <<-EOF
              #!/bin/bash
              cd /opt
              wget -O splunk.tgz "${var.splunk_enterprise_url}"
              tar -xzf splunk.tgz
              /opt/splunk/bin/splunk start --accept-license --answer-yes --no-prompt --seed-passwd ${var.splunk_admin_password}
              /opt/splunk/bin/splunk enable boot-start
              /opt/splunk/bin/splunk enable listen 9997 -auth admin:${var.splunk_admin_password}
              EOF
}

# 3. Splunk Search Head (Connects to Indexer)
resource "aws_instance" "splunk_sh" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.small"
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.splunk_sg.id]
  depends_on             = [aws_instance.splunk_indexer]

  tags = { Name = "Splunk-Search-Head" }

  user_data = <<-EOF
              #!/bin/bash
              cd /opt
              wget -O splunk.tgz "${var.splunk_enterprise_url}"
              tar -xzf splunk.tgz
              /opt/splunk/bin/splunk start --accept-license --answer-yes --no-prompt --seed-passwd ${var.splunk_admin_password}
              /opt/splunk/bin/splunk enable boot-start
              sleep 45
              /opt/splunk/bin/splunk add search-server ${aws_instance.splunk_indexer.private_ip}:8089 -auth admin:${var.splunk_admin_password} -remoteUsername admin -remotePassword ${var.splunk_admin_password}
              EOF
}

# 4. Splunk Universal Forwarder (Sends /var/log to Indexer)
resource "aws_instance" "splunk_uf" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.splunk_sg.id]
  depends_on             = [aws_instance.splunk_indexer]

  tags = { Name = "Splunk-Universal-Forwarder" }

  user_data = <<-EOF
              #!/bin/bash
              cd /opt
              wget -O splunkuf.tgz "${var.splunk_uf_url}"
              tar -xzf splunkuf.tgz
              /opt/splunkforwarder/bin/splunk start --accept-license --answer-yes --no-prompt --seed-passwd ${var.splunk_admin_password}
              /opt/splunkforwarder/bin/splunk enable boot-start
              sleep 45
              /opt/splunkforwarder/bin/splunk add forward-server ${aws_instance.splunk_indexer.private_ip}:9997 -auth admin:${var.splunk_admin_password}
              /opt/splunkforwarder/bin/splunk add monitor /var/log -auth admin:${var.splunk_admin_password}
              EOF
}
