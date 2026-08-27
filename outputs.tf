output "instance_ids" {
  description = "IDs of the EC2 instances."
  value       = aws_instance.this[*].id
}

output "instance_arns" {
  description = "ARNs of the EC2 instances."
  value       = aws_instance.this[*].arn
}

output "instance_names" {
  description = "Names of the EC2 instances."
  value       = aws_instance.this[*].tags["Name"]
}

output "private_ips" {
  description = "Private IP addresses of the EC2 instances."
  value       = aws_instance.this[*].private_ip
}

output "public_ips" {
  description = "Public IP addresses of the EC2 instances."
  value       = aws_instance.this[*].public_ip
}

output "private_dns" {
  description = "Private DNS names of the EC2 instances."
  value       = aws_instance.this[*].private_dns
}

output "public_dns" {
  description = "Public DNS names of the EC2 instances."
  value       = aws_instance.this[*].public_dns
}
