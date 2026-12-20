# --------------------------------------------------
# EKS Cluster IAM Role
# --------------------------------------------------

resource "aws_iam_role" "eks_cluster" {
  name = "bedrock-eks-cluster"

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
    Name = "bedrock-eks-cluster"
  }
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# --------------------------------------------------
# EKS Worker Node IAM Role
# --------------------------------------------------

resource "aws_iam_role" "eks_node" {
  name = "bedrock-eks-node"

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
    Name = "bedrock-eks-node"
  }
}

resource "aws_iam_role_policy_attachment" "eks_node_policies" {
  for_each = toset([
    "AmazonEKSWorkerNodePolicy",
    "AmazonEC2ContainerRegistryPullOnly"
  ])

  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/${each.value}"
}

# --------------------------------------------------
# VPC CNI Add-on IAM Role
# --------------------------------------------------

resource "aws_iam_role" "vpc_cni" {
  name = "bedrock-vpc-cni"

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
    Name = "bedrock-vpc-cni"
  }
}

resource "aws_iam_role_policy_attachment" "vpc_cni" {
  role       = aws_iam_role.vpc_cni.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

# --------------------------------------------------
# AWS Load Balancer Controller Pod Identity Role
# --------------------------------------------------

resource "aws_iam_role" "lbc" {
  name = "bedrock-lbc"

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
    Name = "bedrock-lbc"
  }
}

# --------------------------------------------------
# AWS Load Balancer Controller IAM Policy
# --------------------------------------------------

resource "aws_iam_policy" "lbc" {
  name        = "bedrock-lbc-policy"
  description = "IAM permissions for AWS Load Balancer Controller"

  policy = file("${path.module}/lbc-iam-policy.json")

  tags = {
    Name = "bedrock-lbc-policy"
  }
}

resource "aws_iam_role_policy_attachment" "lbc" {
  role       = aws_iam_role.lbc.name
  policy_arn = aws_iam_policy.lbc.arn
}
# --------------------------------------------------
# Read-Only Developer IAM User
# --------------------------------------------------

resource "aws_iam_user" "developer" {
  name = "bedrock-dev-view"

  tags = {
    Name = "bedrock-dev-view"
  }
}

resource "aws_iam_user_policy_attachment" "developer_readonly" {
  user       = aws_iam_user.developer.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# --------------------------------------------------
# EKS Read-Only Developer Access
# --------------------------------------------------

resource "aws_eks_access_entry" "developer" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_user.developer.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "developer_view" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_user.developer.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"

  access_scope {
    type = "cluster"
  }
  depends_on = [
    aws_eks_access_entry.developer
  ]
}

# --------------------------------------------------
# GitHub Actions OIDC Identity Provider
# --------------------------------------------------

resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]
}

# --------------------------------------------------
# EKS Application Deployment Access
# --------------------------------------------------

resource "aws_eks_access_entry" "app_deploy" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.app_deploy.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "app_deploy_admin" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.app_deploy.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.app_deploy
  ]
}
