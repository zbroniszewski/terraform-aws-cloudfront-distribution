output "enabled" {
  description = "Enabled"
  value       = local.enabled
}

output "distribution_id" {
  value = aws_cloudfront_distribution.default[0].id
}

output "distribution_arn" {
  value = aws_cloudfront_distribution.default[0].arn
}

output "domain_name" {
  value = aws_cloudfront_distribution.default[0].domain_name
}
