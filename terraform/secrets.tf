

# ================================
# REDIS CONNECTION SECRET
# ================================

resource "aws_secretsmanager_secret" "cart_redis" {
  name        = "${var.project_name}/cart-redis"
  description = "Redis connection address for the Online Boutique cart service"

  tags = {
    Name = "${var.project_prefix}-cart-redis-secret"
  }
}

# ==============================
# REDIS SECRET VERSION
# ==============================

resource "aws_secretsmanager_secret_version" "cart_redis" {
  secret_id = aws_secretsmanager_secret.cart_redis.id

  secret_string = "${aws_elasticache_cluster.bedrock_cart.cache_nodes[0].address}:6379"
}
