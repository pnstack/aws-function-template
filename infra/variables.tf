
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Prefix name for shared resources"
  type        = string
  default     = "lambda-mono"
}

variable "functions" {
  description = "Map of Lambda functions"
  type = map(object({
    lambda_zip_path = string
    runtime         = string
    handler         = string
    architecture    = string
    timeout         = number
    memory_size     = number
    env_vars        = map(string)
    routes          = list(string)
  }))
  default = {}
}

variable "enable_http_api" {
  description = "Create API Gateway HTTP API public?"
  type        = bool
  default     = true
}

variable "enable_function_url" {
  description = "Create Lambda Function URLs for all functions?"
  type        = bool
  default     = false
}
