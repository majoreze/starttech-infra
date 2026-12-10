variable "bucket_name" {
  description = "Name of the private S3 frontend bucket"
  type        = string
}

variable "bucket_regional_domain_name" {
  description = "Regional domain name of the S3 frontend bucket"
  type        = string
}

variable "alb_origin_domain_name" {
  description = "DNS name of the Application Load Balancer"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "bucket_arn" {
  description = "ARN of the private S3 frontend bucket"
  type        = string
}
