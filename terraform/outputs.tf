# --------------------------------------------------
# NETWORKING OUTPUTS
# --------------------------------------------------

output "vpc_id" {
  description = "ID of the StartTech VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.networking.private_subnet_ids
}

# --------------------------------------------------
# EKS OUTPUTS
# --------------------------------------------------

output "eks_cluster_name" {
  description = "Name of the StartTech EKS cluster"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "API endpoint of the StartTech EKS cluster"
  value       = module.eks.cluster_endpoint
}

output "eks_node_group_name" {
  description = "Name of the StartTech EKS managed node group"
  value       = module.eks.node_group_name
}

output "eks_node_iam_role_arn" {
  description = "IAM role ARN of the EKS worker nodes"
  value       = module.eks.node_iam_role_arn
}

# --------------------------------------------------
# STORAGE OUTPUTS
# --------------------------------------------------

output "frontend_bucket_name" {
  description = "Name of the private frontend S3 bucket"
  value       = module.storage.bucket_name
}

# --------------------------------------------------
# CLOUDFRONT OUTPUTS
# --------------------------------------------------

output "cloudfront_distribution_id" {
  description = "ID of the StartTech CloudFront distribution"
  value       = try(module.cdn[0].distribution_id, null)
}

output "cloudfront_distribution_domain_name" {
  description = "Domain name of the StartTech CloudFront distribution"
  value       = try(module.cdn[0].distribution_domain_name, null)
}

# --------------------------------------------------
# REDIS OUTPUTS
# --------------------------------------------------

output "redis_cluster_id" {
  description = "Identifier of the StartTech Redis cluster"
  value       = module.database.redis_cluster_id
}

output "redis_endpoint" {
  description = "Private endpoint address of the Redis cluster"
  value       = module.database.redis_endpoint
}

output "redis_port" {
  description = "Port used by the Redis cluster"
  value       = module.database.redis_port
}
