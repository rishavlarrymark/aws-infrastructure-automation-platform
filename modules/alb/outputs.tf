# ALB SECURITY GROUP

output "alb_security_group_id" {
  description = "Security group ID of the Application Load Balancer."
  value       = aws_security_group.alb_sg.id
}

# APPLICATION LOAD BALANCER

output "alb_id" {
  description = "Application Load Balancer ID."
  value       = aws_lb.alb.id
}

output "alb_arn" {
  description = "Application Load Balancer ARN."
  value       = aws_lb.alb.arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer."
  value       = aws_lb.alb.dns_name
}

# TARGET GROUP

output "target_group_arn" {
  description = "ARN of the application target group."
  value       = aws_lb_target_group.app.arn
}