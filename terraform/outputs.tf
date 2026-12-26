output "master_public_ip" {
  description = "Public IP of the master node"
  value       = aws_instance.nodes["master"].public_ip
}

output "worker_public_ip" {
  description = "Public IP of the worker node"
  value       = aws_instance.nodes["worker"].public_ip
}

output "master_instance_id" {
  description = "Instance ID of the master node"
  value       = aws_instance.nodes["master"].id
}

output "worker_instance_id" {
  description = "Instance ID of the worker node"
  value       = aws_instance.nodes["worker"].id
}

output "security_group_id" {
  description = "ID of the OpsNest security group"
  value       = aws_security_group.opsnest.id
}
