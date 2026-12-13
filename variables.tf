variable "org_name" {
  type        = string
  description = "The name of the GitHub organization where the CodeBuild runners will be used."
}

variable "codebuild_service_role_arn" {
  type        = string
  description = "The ARN of the IAM service role for the CodeBuild projects to assume."

  validation {
    condition     = can(regex("^arn:aws(-[a-z]+)?:iam::[0-9]{12}:role/.+$", var.codebuild_service_role_arn))
    error_message = "codebuild_service_role_arn must be a valid AWS IAM role ARN."
  }
}

variable "codestar_connection_name" {
  type        = string
  default     = ""
  description = "The name for a new CodeStar connection to create. Mutually exclusive with 'codestar_connection_arn'."
}

variable "codestar_connection_arn" {
  type        = string
  default     = ""
  description = "The ARN of an existing CodeStar Connection to use for GitHub authentication. Mutually exclusive with 'codestar_connection_name'."
}

variable "runners" {
  type = map(object({
    compute_type = optional(string, "BUILD_GENERAL1_SMALL")
    image        = optional(string, "aws/codebuild/amazonlinux-aarch64-standard:3.0")
    type         = optional(string, "ARM_CONTAINER")
  }))
  description = "A map of runner configurations keyed by repository name, each specifying compute type, image, and environment type. Repository name is the map key."
}