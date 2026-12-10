# --------------------------------------------------
# REDIS SECURITY GROUP
# --------------------------------------------------

resource "aws_security_group" "redis" {
  name        = "${var.cluster_id}-sg"
  description = "Allow Redis access from the EKS cluster"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Redis traffic from EKS"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [var.allowed_security_group_id]
  }

  tags = {
    Name = "${var.cluster_id}-sg"
  }
}

# --------------------------------------------------
# REDIS SUBNET GROUP
# --------------------------------------------------

resource "aws_elasticache_subnet_group" "redis" {
  name        = "${var.cluster_id}-subnet-group"
  description = "Private subnets for StartTech Redis"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name = "${var.cluster_id}-subnet-group"
  }
}

# --------------------------------------------------
# REDIS ELASTICACHE CLUSTER
# --------------------------------------------------

resource "aws_elasticache_cluster" "redis" {
  cluster_id           = var.cluster_id
  engine               = "redis"
  node_type            = var.node_type
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  port                 = 6379

  subnet_group_name  = aws_elasticache_subnet_group.redis.name
  security_group_ids = [aws_security_group.redis.id]

  apply_immediately = true

  tags = {
    Name        = var.cluster_id
    Environment = "production"
  }
}
