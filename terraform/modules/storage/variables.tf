variable "bucket_name" {
  description = "Globally unique name for the StartTech frontend S3 bucket"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}
