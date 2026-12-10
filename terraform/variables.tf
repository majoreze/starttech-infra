variable "aws_region" {
  description = "AWS region where StartTech infrastructure will be deployed"
  type        = string
  default     = "us-east-1"
}

variable "frontend_bucket_name" {
  description = "Globally unique name for the StartTech frontend S3 bucket"
  type        = string
}

variable "alb_origin_domain_name" {
  description = "DNS name of the ALB used as the CloudFront backend origin"
  type        = string
  default     = null
  nullable    = true
}
