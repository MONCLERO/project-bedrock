
# =====================================
# ELASTICACHE SECURITY GROUP
# =====================================

resource "aws_security_group" "bedrock_cache" {
  name        = "${var.project_prefix}-cache-sg"
  description = "Allow Redis access from within the Project Bedrock VPC"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Redis access from VPC only"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-cache-sg"
  }
}

# =================================
# ELASTICACHE SUBNET GROUP
# =================================

resource "aws_elasticache_subnet_group" "bedrock_cache" {
  name        = "${var.project_prefix}-cache-subnets"
  description = "Private subnets for Project Bedrock Redis"

  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${var.project_prefix}-cache-subnets"
  }
}

# ===================
# REDIS CLUSTER
# ===================

resource "aws_elasticache_cluster" "bedrock_cart" {
  cluster_id                 = "${var.project_prefix}-cart-redis"
  engine                     = "redis"
  node_type                  = "cache.t4g.micro"
  num_cache_nodes            = 1
  subnet_group_name          = aws_elasticache_subnet_group.bedrock_cache.name
  security_group_ids         = [aws_security_group.bedrock_cache.id]
  transit_encryption_enabled = false

  tags = {
    Name = "${var.project_prefix}-cart-redis"
  }
}
