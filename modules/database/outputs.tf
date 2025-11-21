output "rds_endpoint" {
  description = "The endpoint of the database (simulated for LocalStack)"
  value       = "localhost:3306" # Simulated endpoint for LocalStack testing
}

output "db_name" {
  description = "The name of the database"
  value       = "obeliondb"
}

output "db_security_group_id" {
  description = "The security group ID for the database"
  value       = aws_security_group.database.id
}
