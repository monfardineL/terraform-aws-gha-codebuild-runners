# Basic Example - AWS CodeBuild Runner for GitHub Actions
#
# This example creates a CodeBuild runner for a single repository
# with a new CodeStar connection for GitHub authentication and a custom IAM role.

resource "aws_iam_role" "codebuild_runner" {
  name = "codebuild-gha-runner-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
      }
    ]
  })
}

# Attach least-privilege permissions needed by your workflows.
# At minimum, CodeBuild needs CloudWatch Logs and CodeConnections permissions.
resource "aws_iam_role_policy" "codebuild_runner" {
  name = "codebuild-gha-runner-policy"
  role = aws_iam_role.codebuild_runner.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/codebuild/github-runner-*"
      },
      {
        Effect = "Allow"
        Action = [
          "codestar-connections:UseConnection",
          "codestar-connections:GetConnectionToken",
          "codestar-connections:PassConnection",
          "codeconnections:UseConnection",
          "codeconnections:GetConnectionToken",
          "codeconnections:PassConnection"
        ]
        Resource = module.codebuild-runners.codestar_connection_arn
      }
    ]
  })
}

module "codebuild-runners" {
  source = "../../"

  org_name                   = "myorg"
  codebuild_service_role_arn = aws_iam_role.codebuild_runner.arn
  codestar_connection_name   = "github-myorg"

  runners = {
    # Repository name as key, configuration as value
    "my-terraform-repo" = {
      compute_type = "BUILD_GENERAL1_SMALL"
      image        = "aws/codebuild/amazonlinux-aarch64-standard:3.0"
      type         = "ARM_CONTAINER"
    }
  }
}

# Output the CodeBuild project ARNs
output "codebuild_project_arns" {
  description = "ARNs of the created CodeBuild projects"
  value       = module.codebuild-runners.codebuild_project_arns
}
