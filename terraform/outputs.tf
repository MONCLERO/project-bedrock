

data "aws_caller_identity" "current" {}

output "region" {
  description = "AWS region used by Project Bedrock"
  value       = var.aws_region
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "vpc_id" {
  description = "Project Bedrock VPC ID"
  value       = aws_vpc.main.id
}

output "ecr_repository_prefix" {
  description = "Base URL for Project Bedrock ECR repositories"
  value       = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.project_name}"
}

output "redis_endpoint" {
  description = "ElastiCache Redis endpoint"
  value       = aws_elasticache_cluster.bedrock_cart.cache_nodes[0].address
}

output "redis_secret_name" {
  description = "Secrets Manager name containing the Redis connection string"
  value       = aws_secretsmanager_secret.cart_redis.name
}

output "github_actions_role_arn" {
  description = "IAM role assumed by GitHub Actions through OIDC"
  value       = aws_iam_role.github_actions.arn
}

output "project_name" {
  description = "Name of the Project Bedrock deployment"
  value       = var.project_name
}