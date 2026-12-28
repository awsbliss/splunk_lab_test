variable "aws_region" {
  description = "AWS region to deploy Splunk instances"
  default     = "ap-southeast-2" # Sydney region
}

variable "key_name" {
  description = "Name of your existing AWS EC2 Key Pair"
  type        = string
}

variable "splunk_admin_password" {
  description = "Password for Splunk admin user (min 8 chars)"
  type        = string
  sensitive   = true
}

variable "splunk_enterprise_url" {
  description = "Direct wget URL for Splunk Enterprise (.tgz)"
  type        = string
}

variable "splunk_uf_url" {
  description = "Direct wget URL for Splunk Universal Forwarder (.tgz)"
  type        = string
}

# Automatically finds the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

