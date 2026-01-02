
output "aws_region" {
  value       = var.aws_region
  description = "AWS region"
}

output "lambda_function_names" {
  value       = { for k, v in aws_lambda_function.this : k => v.function_name }
  description = "Map of function key to Lambda function name"
}

output "lambda_function_urls" {
  value       = { for k, v in aws_lambda_function_url.public : k => v.function_url }
  description = "Map of function key to public URL, empty if not enabled"
}

output "http_api_endpoint" {
  value       = try(aws_apigatewayv2_api.http[0].api_endpoint, null)
  description = "Public endpoint (HTTP API), null if disabled"
}
