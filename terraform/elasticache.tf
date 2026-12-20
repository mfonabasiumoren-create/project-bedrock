resource "aws_security_group" "cache" {
  name        = "bedrock-cache-sg"
  description = "Allow Redis traffic from within the VPC"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Redis access from VPC"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bedrock-cache-sg"
  }
}

resource "aws_elasticache_subnet_group" "cache" {
  name        = "bedrock-cache-subnets"
  description = "Private subnets for Bedrock Redis"

  subnet_ids = [
    for subnet in aws_subnet.private : subnet.id
  ]

  tags = {
    Name = "bedrock-cache-subnets"
  }
}
resource "aws_elasticache_cluster" "cart" {
  cluster_id                 = "bedrock-cart-redis"
  engine                     = "redis"
  node_type                  = "cache.t4g.micro"
  num_cache_nodes            = 1
  subnet_group_name          = aws_elasticache_subnet_group.cache.name
  security_group_ids         = [aws_security_group.cache.id]
  parameter_group_name       = "default.redis7"
  transit_encryption_enabled = false

  tags = {
    Name = "bedrock-cart-redis"
  }
}