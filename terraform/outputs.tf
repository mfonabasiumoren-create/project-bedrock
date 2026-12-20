output "region" {
  description = "AWS region used for the deployment."
  value       = "us-east-1"
}

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "Endpoint of the EKS cluster."
  value       = aws_eks_cluster.main.endpoint
}

output "vpc_id" {
  description = "ID of the project VPC."
  value       = aws_vpc.main.id
}

output "ecr_repository_prefix" {
  description = "Prefix for the project's ECR repositories."
  value       = "${aws_ecr_repository.services["adservice"].registry_id}.dkr.ecr.us-east-1.amazonaws.com/project-bedrock"
}

output "redis_endpoint" {
  description = "Address of the Redis cluster."
  value       = aws_elasticache_cluster.cart.cache_nodes[0].address
}

output "redis_secret_name" {
  description = "Name of the Redis connection secret."
  value       = aws_secretsmanager_secret.cart_redis.name
}

output "terraform_plan_role_arn" {
  description = "ARN of the GitHub Actions Terraform plan role."
  value       = aws_iam_role.terraform_plan.arn
}

output "terraform_apply_role_arn" {
  description = "ARN of the GitHub Actions Terraform apply role."
  value       = aws_iam_role.terraform_apply.arn
}

output "ecr_build_role_arn" {
  description = "ARN of the GitHub Actions ECR build role."
  value       = aws_iam_role.ecr_build.arn
}

output "app_deploy_role_arn" {
  description = "ARN of the assessment-required GitHub Actions role."
  value       = aws_iam_role.app_deploy.arn
}