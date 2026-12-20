# --------------------------------------------------
# GitHub Actions OIDC Role Separation
# --------------------------------------------------

locals {
  github_repository = "mfonabasiumoren-create/project-bedrock"
  github_oidc_aud   = "sts.amazonaws.com"

  github_repository_immutable = "repo:mfonabasiumoren-create@279785411/project-bedrock@1492723826"
}

# --------------------------------------------------
# 1. Terraform Plan Role
# --------------------------------------------------

resource "aws_iam_role" "terraform_plan" {
  name = "bedrock-terraform-plan"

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
          "token.actions.githubusercontent.com:aud" = local.github_oidc_aud
          "token.actions.githubusercontent.com:sub" = "${local.github_repository_immutable}:pull_request"
        }
      }
    }]
  })

  tags = {
    Name    = "bedrock-terraform-plan"
    Project = "barakat-2026-capstone"
  }
}

# --------------------------------------------------
# 2. Terraform Apply Role
# --------------------------------------------------

resource "aws_iam_role" "terraform_apply" {
  name = "bedrock-terraform-apply"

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
          "token.actions.githubusercontent.com:aud" = local.github_oidc_aud
          "token.actions.githubusercontent.com:sub" = "${local.github_repository_immutable}:environment:production"
        }
      }
    }]
  })

  tags = {
    Name    = "bedrock-terraform-apply"
    Project = "barakat-2026-capstone"
  }
}

# --------------------------------------------------
# 3. ECR Image Build Role
# --------------------------------------------------

resource "aws_iam_role" "ecr_build" {
  name = "bedrock-ecr-build"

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
          "token.actions.githubusercontent.com:aud" = local.github_oidc_aud
          "token.actions.githubusercontent.com:sub" = "${local.github_repository_immutable}:ref:refs/heads/main"
        }
      }
    }]
  })

  tags = {
    Name    = "bedrock-ecr-build"
    Project = "barakat-2026-capstone"
  }
}

# --------------------------------------------------
# 4. Application Deployment Role
# --------------------------------------------------

resource "aws_iam_role" "app_deploy" {
  name = "bedrock-github-actions"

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
          "token.actions.githubusercontent.com:aud" = local.github_oidc_aud
        }
        StringLike = {
          "token.actions.githubusercontent.com:sub" = "${local.github_repository_immutable}:*"
        }
      }
    }]
  })

  tags = {
    Name    = "bedrock-github-actions"
    Project = "barakat-2026-capstone"
  }
}
# --------------------------------------------------
# Assessment-required GitHub Actions permissions
# --------------------------------------------------

resource "aws_iam_role_policy_attachment" "github_actions_admin" {
  role       = aws_iam_role.app_deploy.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
resource "aws_iam_role_policy_attachment" "ecr_build" {
  role       = aws_iam_role.ecr_build.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"
}