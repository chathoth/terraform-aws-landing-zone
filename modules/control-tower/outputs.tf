output "landing_zone_arn" {
  description = "ARN of the Control Tower landing zone."
  value       = aws_controltower_landing_zone.this.arn
}

output "landing_zone_status" {
  description = "Deployment status of the landing zone."
  value       = aws_controltower_landing_zone.this.latest_available_version
}
