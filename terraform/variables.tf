variable "aws_region" {
  description = "AWS region to deploy resources"
  default     = "eu-north-1"
}

variable "ami_id" {
  description = "AMI ID for Ubuntu 20.04 LTS"
  default     = "ami-0b8e4d801c75b0f0d"
}

variable "key_name" {
  description = "Name of the SSH key pair for EC2 instances"
  default     = "ubuntu-key"
}

variable "private_key_path" {
  description = "Path to the private key file for SSH access"
  default     = "~/.ssh/ubuntu-key.pem"
}

variable "docker_username" {
  description = "Your Docker Hub username for container images"
  default     = "shivam19431"
}

variable "db_root_password" {
  description = "Root password for MySQL database"
  default     = "id2241011186"
  sensitive   = true
}