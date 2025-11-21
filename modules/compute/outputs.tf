output "frontend_id" {
  description = "The ID of the frontend instance"
  value       = aws_instance.frontend.id
}

output "backend_id" {
  description = "The ID of the backend instance"
  value       = aws_instance.backend.id
}

output "frontend_public_ip" {
  description = "The public IP of the frontend instance"
  value       = aws_instance.frontend.public_ip
}

output "backend_public_ip" {
  description = "The public IP of the backend instance"
  value       = aws_instance.backend.public_ip
}

output "backend_sg_id" {
  description = "The ID of the backend security group"
  value       = aws_security_group.backend.id
}
