resource "aws_secretsmanager_secret" "cart_redis" {
  name        = "project-bedrock/cart-redis"
  description = "Redis connection endpoint for the InnovateMart cart service"

  tags = {
    Name = "project-bedrock-cart-redis"
  }
}

resource "aws_secretsmanager_secret_version" "cart_redis" {
  secret_id = aws_secretsmanager_secret.cart_redis.id

  secret_string = "${aws_elasticache_cluster.cart.cache_nodes[0].address}:6379"
}