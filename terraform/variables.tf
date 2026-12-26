variable "aws_region" {
  description = "AWS region where the OpsNest infrastructure is deployed (fixed to the project region assigned to this account)"
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type for the master and worker nodes"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of the EC2 key pair used for SSH access to the instances"
  type        = string
  default     = "opsnest-key"
}

variable "team_ip" {
  description = "Team public IP allowed to SSH to the instances (port 22 on the security group)"
  type        = string

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$", var.team_ip))
    error_message = "team_ip must be a single IPv4 address, e.g. \"203.0.113.10\" (supplied via the gitignored terraform.tfvars)."
  }
}

variable "public_key_path" {
  description = "Path to the local SSH public key uploaded to AWS as the EC2 key pair (the private key never leaves this machine)"
  type        = string
  default     = "~/.ssh/opsnest.pub"
}
