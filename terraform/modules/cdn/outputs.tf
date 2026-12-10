output "distribution_id" {
  description = "ID of the StartTech CloudFront distribution"
  value       = aws_cloudfront_distribution.main.id
}

output "distribution_arn" {
  description = "ARN of the StartTech CloudFront distribution"
  value       = aws_cloudfront_distribution.main.arn
}

output "distribution_domain_name" {
  description = "Domain name of the CloudFront distribution"
  value       = aws_cloudfront_distribution.main.domain_name
}

output "origin_access_control_id" {
  description = "ID of the frontend S3 Origin Access Control"
  value       = aws_cloudfront_origin_access_control.frontend.id
}
