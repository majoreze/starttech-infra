output "redis_cluster_id" {
  description = "Identifier of the StartTech Redis cluster"
  value       = aws_elasticache_cluster.redis.cluster_id
}

output "redis_endpoint" {
  description = "Primary endpoint address of the Redis cluster"
  value       = aws_elasticache_cluster.redis.cache_nodes[0].address
}

output "redis_port" {
  description = "Port used by the Redis cluster"
  value       = aws_elasticache_cluster.redis.port
}

output "redis_security_group_id" {
  description = "Security group ID attached to Redis"
  value       = aws_security_group.redis.id
}
