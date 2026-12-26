variable "aws_region" {
  description = "AWS region where the OpsNest infrastructure is deployed"
  type        = string
  default     = "eu-west-3"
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
