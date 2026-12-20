
# ===================================
# ECR REPO DEFINITIONS - SERVICE LIST 
# ===================================

locals {
  ecr_services = toset([
    "adservice",
    "cartservice",
    "checkoutservice",
    "currencyservice",
    "emailservice",
    "frontend",
    "loadgenerator",
    "paymentservice",
    "productcatalogservice",
    "recommendationservice",
    "shippingservice"
  ])
}

# =============================================================================
# ECR REPOSITORIES - Terra iterates through set & creates one repo per service 
# =============================================================================

resource "aws_ecr_repository" "services" {
  for_each = local.ecr_services

  name                 = "${var.project_name}/${each.value}"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name    = "${var.project_name}-${each.value}"
    Service = each.value
  }
}

# ==================================
# ECR LIFECYCLE POLICIES
# ==================================

resource "aws_ecr_lifecycle_policy" "services" {
  for_each = local.ecr_services

  repository = aws_ecr_repository.services[each.key].name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Retain only the latest 10 images"

        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }

        action = {
          type = "expire"
        }
      }
    ]
  })
}
