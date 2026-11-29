output "load_balancer_dns_name" {
  value = module.alb.load_balancer_dns_name
}

output "target_group_arn" {
  value = module.alb.target_group_arn
}

output "https_enabled" {
  value = module.alb.https_enabled
}
