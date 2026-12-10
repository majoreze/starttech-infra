variable "cluster_id" {
  description = "Identifier for the StartTech Redis cluster"
  type        = string
}

variable "node_type" {
  description = "ElastiCache node instance type"
  type        = string
  default     = "cache.t3.micro"
}

variable "vpc_id" {
  description = "ID of the VPC hosting the Redis cluster"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the Redis subnet group"
  type        = list(string)
}

variable "allowed_security_group_id" {
  description = "EKS security group permitted to access Redis"
  type        = string
}
