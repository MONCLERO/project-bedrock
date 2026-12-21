
# ================================================================================
# EKS CLUSTER IAM ROLE - Control plane manages AWS resources required by cluster
# ================================================================================

resource "aws_iam_role" "eks_cluster" {
  name = "${var.project_name}-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.project_name}-eks-cluster-role"
  }
}

resource "aws_iam_role_policy_attachment" "eks_cluster" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# =============================================================================================================
# EKS WORKER NODE IAM ROLE - Worker nodes comms with EKS, network config and pull container images
# =============================================================================================================

resource "aws_iam_role" "eks_nodes" {
  name = "${var.project_name}-eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "${var.project_name}-eks-node-role"
  }
}

resource "aws_iam_role_policy_attachment" "eks_nodes_worker" {
  role       = aws_iam_role.eks_nodes.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_nodes_cni" {
  role       = aws_iam_role.eks_nodes.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_nodes_ecr" {
  role       = aws_iam_role.eks_nodes.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}

# ========================================================================================
# LOAD BALANCER CONTROLLER IAM POLICY - Permissions to create and manage load balancers
# ========================================================================================

resource "aws_iam_policy" "bedrock_lbc" {
  name        = "${var.project_name}-lbc-policy"
  description = "IAM permissions for AWS Load Balancer Controller"

  policy = file("${path.module}/iam_policy.json")
}

# ======================================================================================
# LBC IAM ROLE EKS POD IDENTITY - Allows controller K8s service acct to assume IAM role
# ======================================================================================

resource "aws_iam_role" "bedrock_lbc" {
  name = "${var.project_prefix}-lbc"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "pods.eks.amazonaws.com"
      }
      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
    }]
  })

  tags = {
    Name = "${var.project_prefix}-lbc"
  }
}

resource "aws_iam_role_policy_attachment" "bedrock_lbc" {
  role       = aws_iam_role.bedrock_lbc.name
  policy_arn = aws_iam_policy.bedrock_lbc.arn
}

# ==================================== 
# GITHUB ACTIONS OIDC PROVIDER 
# ====================================

resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]

  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1"
  ]

  tags = {
    Name = "github-actions-oidc"
  }
}

# ==================================== 
# GITHUB ACTIONS IAM ROLE 
# ==================================== 

resource "aws_iam_role" "github_actions" {
  name = "${var.project_prefix}-github-actions"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Federated = aws_iam_openid_connect_provider.github.arn
      }

      Action = "sts:AssumeRoleWithWebIdentity"

      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }

        StringLike = {
          "token.actions.githubusercontent.com:sub" = [
            "repo:MONCLERO@155322935/project-bedrock@1487208793:pull_request",
            "repo:MONCLERO@155322935/project-bedrock@1487208793:environment:production",
            "repo:MONCLERO@155322935/project-bedrock@1487208793:ref:refs/heads/main"
          ]
        }
      }
    }]
  })

  tags = {
    Name = "${var.project_prefix}-github-actions"
  }
}

# ==================================== 
# GITHUB ACTIONS PERMISSIONS 
# ====================================

resource "aws_iam_role_policy_attachment" "github_actions_admin" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# ================================
# GITHUB ACTIONS EKS ACCESS ENTRY
# ================================

resource "aws_eks_access_entry" "github_actions" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.github_actions.arn
  type          = "STANDARD"
}

# ====================================
# GITHUB ACTIONS EKS ADMIN POLICY
# ====================================

resource "aws_eks_access_policy_association" "github_actions" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.github_actions.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.github_actions
  ]
}

# ==============================
# DEVELOPER READ-ONLY IAM USER
# ==============================

resource "aws_iam_user" "bedrock_dev_view" {
  name = "${var.project_prefix}-dev-view"

  tags = {
    Name = "${var.project_prefix}-dev-view"
  }
}

# =====================================
# DEVELOPER READ-ONLY AWS PERMISSIONS
# =====================================

resource "aws_iam_user_policy_attachment" "bedrock_dev_view" {
  user       = aws_iam_user.bedrock_dev_view.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# =============================
# EKS DEVELOPER ACCESS ENTRY
# =============================

resource "aws_eks_access_entry" "bedrock_dev_view" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_user.bedrock_dev_view.arn
  type          = "STANDARD"
}

# =======================================
# EKS DEVELOPER VIEW POLICY ASSOCIATION
# =======================================

resource "aws_eks_access_policy_association" "bedrock_dev_view" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_user.bedrock_dev_view.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.bedrock_dev_view
  ]
}
