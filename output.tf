output "ec2_public_ip" {
  description = "Public IP of the EC2"
  value       = aws_instance.monitoring_ec2.public_ip
}

output "ec2_id" {
  description = "EC2 instance ID"
  value       = aws_instance.monitoring_ec2.id
}