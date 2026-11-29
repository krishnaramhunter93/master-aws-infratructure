output "load_balancer_arn" {
  description = "ARN of the Application Load Balancer."
  value       = aws_lb.this.arn
}

output "load_balancer_dns_name" {
  description = "AWS-generated ALB DNS name."
  value       = aws_lb.this.dns_name
}

output "load_balancer_zone_id" {
  description = "Route 53 hosted-zone ID for the ALB alias target."
  value       = aws_lb.this.zone_id
}

output "load_balancer_security_group_id" {
  description = "Security group ID attached to the ALB."
  value       = aws_security_group.alb.id
}

output "target_group_arn" {
  description = "Target group ARN for an Auto Scaling Group or registered instances."
  value       = aws_lb_target_group.this.arn
}

output "certificate_arn" {
  description = "Validated ACM certificate ARN, or null until HTTPS is enabled."
  value       = try(aws_acm_certificate_validation.this[0].certificate_arn, null)
}

output "https_enabled" {
  description = "Whether a hostname and Route 53 zone were supplied for HTTPS."
  value       = local.https_enabled
}
