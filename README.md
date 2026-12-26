# AWS CodeBuild Runner for GitHub Actions

[![CI](https://github.com/monfardineL/terraform-aws-gha-codebuild-runners/actions/workflows/ci.yaml/badge.svg)](https://github.com/monfardineL/terraform-aws-gha-codebuild-runners/actions/workflows/ci.yaml)
[![Release](https://github.com/monfardineL/terraform-aws-gha-codebuild-runners/actions/workflows/release.yaml/badge.svg)](https://github.com/monfardineL/terraform-aws-gha-codebuild-runners/actions/workflows/release.yaml)

This Terraform module creates AWS CodeBuild projects that can be used as runners for GitHub Actions workflows. It provides a secure and scalable way to run your CI/CD pipelines on AWS infrastructure while maintaining tight integration with your GitHub repositories.

## Usage

### Basic Example

```hcl
resource "aws_iam_role" "codebuild_runner" {
  name = "codebuild-gha-runner-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "codebuild.amazonaws.com" }
      }
    ]
  })
}

module "codebuild-runners" {
  source  = "monfardineL/gha-codebuild-runners/aws"
  version = "~> 2.0"

  org_name                   = "myorg"
  codebuild_service_role_arn = aws_iam_role.codebuild_runner.arn
  codestar_connection_name   = "github-myorg"

  runners = {
    "my-repo" = {
      compute_type = "BUILD_GENERAL1_SMALL"
      image        = "aws/codebuild/amazonlinux-aarch64-standard:3.0"
      type         = "ARM_CONTAINER"
    }
  }
}
```

See [examples/basic/main.tf](./examples/basic/main.tf) for the full IAM policy (CloudWatch Logs + CodeConnections).

### IAM Service Role

You must provide your own IAM role ARN via `codebuild_service_role_arn`. This ensures least-privilege access tailored to what your GitHub Actions workflows need to deploy.

At minimum, the role must:
1. Allow `codebuild.amazonaws.com` to assume it (`sts:AssumeRole`).
2. Allow writing logs to CloudWatch Logs (`/aws/codebuild/github-runner-*`).
3. Allow using the CodeStar/CodeConnections connection (`codestar-connections:UseConnection`, `codeconnections:UseConnection`, etc.).

See [examples/basic](./examples/basic/main.tf) for a complete working IAM role example.

### CodeStar Connection Setup

When creating a new CodeStar connection (`codestar_connection_name`), the connection starts in a `PENDING` state and must be authorized once in the AWS Console. See [doc/CONNECTION.md](./doc/CONNECTION.md) for a step-by-step guide with screenshots.

## Known Limitations

- **SHA-256 repositories are not supported:** AWS CodeBuild's GitHub Actions webhook rejects SHA-256 commit IDs and expects 40-character SHA-1 commit hashes.

<!-- BEGIN_TF_DOCS -->


## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.68 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.68.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_codebuild_project.github_runner](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codebuild_project) | resource |
| [aws_codebuild_source_credential.codeconnection_credentials](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codebuild_source_credential) | resource |
| [aws_codebuild_webhook.github_webhook](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codebuild_webhook) | resource |
| [aws_codestarconnections_connection.github](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codestarconnections_connection) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_codebuild_service_role_arn"></a> [codebuild\_service\_role\_arn](#input\_codebuild\_service\_role\_arn) | The ARN of the IAM service role for the CodeBuild projects to assume. | `string` | n/a | yes |
| <a name="input_codestar_connection_arn"></a> [codestar\_connection\_arn](#input\_codestar\_connection\_arn) | The ARN of an existing CodeStar Connection to use for GitHub authentication. Mutually exclusive with 'codestar\_connection\_name'. | `string` | `""` | no |
| <a name="input_codestar_connection_name"></a> [codestar\_connection\_name](#input\_codestar\_connection\_name) | The name for a new CodeStar connection to create. Mutually exclusive with 'codestar\_connection\_arn'. | `string` | `""` | no |
| <a name="input_org_name"></a> [org\_name](#input\_org\_name) | The name of the GitHub organization where the CodeBuild runners will be used. | `string` | n/a | yes |
| <a name="input_runners"></a> [runners](#input\_runners) | A map of runner configurations keyed by repository name, each specifying compute type, image, and environment type. Repository name is the map key. | <pre>map(object({<br/>    compute_type = optional(string, "BUILD_GENERAL1_SMALL")<br/>    image        = optional(string, "aws/codebuild/amazonlinux-aarch64-standard:3.0")<br/>    type         = optional(string, "ARM_CONTAINER")<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_codebuild_project_arns"></a> [codebuild\_project\_arns](#output\_codebuild\_project\_arns) | Map of CodeBuild project ARNs keyed by repository name |
| <a name="output_codebuild_project_names"></a> [codebuild\_project\_names](#output\_codebuild\_project\_names) | Map of CodeBuild project names keyed by repository name |
| <a name="output_codestar_connection_arn"></a> [codestar\_connection\_arn](#output\_codestar\_connection\_arn) | The ARN of the CodeStar connection (either created or provided) |
| <a name="output_codestar_connection_status"></a> [codestar\_connection\_status](#output\_codestar\_connection\_status) | The status of the CodeStar connection (only available for created connections) |
<!-- END_TF_DOCS -->

## Examples

See the [examples](./examples/) directory for complete working examples:

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Run `terraform fmt` and `terraform validate`
6. Submit a pull request

## License

This module is licensed under the GPL-3.0 License. See [LICENSE](LICENSE) for full details.

## Authors

- [monfardineL](https://github.com/monfardineL)

## Support

If you have any questions or issues, please open an issue on GitHub.
