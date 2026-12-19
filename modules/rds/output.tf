
# RDS INSTANCE OUTPUTS

output "rds_instance_id" {
  description = "Unique identifier of the RDS database instance for resource management and referencing."
  value       = aws_db_instance.rds.id
}

output "rds_resource_id" {
  description = "AWS-generated immutable resource identifier of the RDS database instance."
  value       = aws_db_instance.rds.resource_id
}



# DATABASE CONNECTION OUTPUTS

output "rds_endpoint" {
  description = "DNS hostname used by application resources to establish a connection to the RDS database."
  value       = aws_db_instance.rds.address
}

output "rds_port" {
  description = "TCP port on which the PostgreSQL database accepts incoming connections."
  value       = aws_db_instance.rds.port
}

output "rds_name" {
  description = "Name of the initial PostgreSQL database created within the RDS instance."
  value       = aws_db_instance.rds.db_name
}

output "rds_username" {
  description = "Master username used to authenticate with the RDS database."
  value       = aws_db_instance.rds.username
  sensitive   = true
}

output "master_user_secret_arn" {
  description = "ARN of the RDS-managed master credentials secret."
  value       = aws_db_instance.rds.master_user_secret[0].secret_arn
}

# RDS NETWORK OUTPUTS

output "rds_subnet_group_name" {
  description = "Name of the DB subnet group that defines the subnets available to the RDS instance."
  value       = aws_db_subnet_group.rds.name
}