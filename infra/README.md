# Terraform Infra for Lambda Monorepo

Deploy multiple Lambda functions with a single API Gateway HTTP API.

## Requirements

- Terraform >= 1.5
- AWS credentials configured

## Usage

1. Package functions and sync Terraform inputs:
   ```bash
   node ../scripts/sync-terraform.js
   ```
2. Apply Terraform:
   ```bash
   terraform init
   terraform apply -auto-approve
   ```

## Outputs

- HTTP API endpoint:
  ```bash
  terraform output -raw http_api_endpoint
  ```
- Function names map:
  ```bash
  terraform output -json lambda_function_names
  ```
- Function URLs (if enabled):
  ```bash
  terraform output -json lambda_function_urls
  ```

## Customize

Edit `terraform.tfvars` or pass `-var`:

- `aws_region`, `project_name`, `enable_http_api`, `enable_function_url`

Function-specific settings are loaded from:

- `../functions/<name>/function.json`

## Notes

- CORS is open for development; restrict in production.
- Enable Function URLs only when needed.

## Giai thich resources

### Nhom bien va provider

- `variable "aws_region"`: Vung AWS mac dinh, duoc dung boi provider de xac dinh region.
- `variable "project_name"`: Tien to ten tai nguyen de gom nhom va de quan ly.
- `variable "functions"`: Map cau hinh cho tung function (runtime, handler, zip, env, routes).
- `variable "enable_http_api"`: Bat/tat API Gateway HTTP API.
- `variable "enable_function_url"`: Bat/tat Function URL cho tat ca function.
- `provider "aws"`: Khoi tao provider AWS theo `aws_region`.

### Lambda va log

- `aws_lambda_function.this`: Tao Lambda cho tung phan tu trong `var.functions`; dat ten theo `${project_name}-${function_key}`; gan runtime/handler/arch/timeout/memory; nhan file zip va hash de tu dong redeploy khi code thay doi; inject env vars.
- `aws_iam_role.lambda_exec`: Tao IAM role cho tung Lambda, cho phep Lambda assume role.
- `aws_iam_role_policy_attachment.basic_logs`: Gan policy AWSLambdaBasicExecutionRole de ghi log vao CloudWatch.
- `aws_cloudwatch_log_group.lambda`: Tao log group `/aws/lambda/${project_name}-${function_key}` va giu log 14 ngay.

### API Gateway HTTP API

- `aws_apigatewayv2_api.http`: Tao HTTP API (count = 1 neu enable), bat CORS cho tat ca origin/method de dev.
- `aws_apigatewayv2_integration.lambda_proxy`: Tao integration AWS_PROXY tu API vao Lambda tuong ung (payload v2.0).
- `aws_apigatewayv2_route.routes`: Tao cac route theo `fn.routes`; moi route map toi integration cua function.
- `aws_apigatewayv2_stage.default`: Tao stage `$default` va auto deploy de co endpoint ngay.
- `aws_lambda_permission.apigw_invoke`: Cho phep API Gateway goi Lambda, gioi han `source_arn` theo API.

### Function URL (tuy chon)

- `aws_lambda_function_url.public`: Tao Function URL public (authorization NONE) cho tung Lambda neu enable, co CORS.
- `aws_lambda_permission.public_url`: Cho phep invoke qua Function URL (action `lambda:InvokeFunctionUrl`).
- `aws_lambda_permission.public_invoke`: Cho phep invoke trực tiep Lambda (action `lambda:InvokeFunction`) cho public.

### Outputs

- `output "aws_region"`: Region dang dung.
- `output "lambda_function_names"`: Map key -> ten Lambda.
- `output "lambda_function_urls"`: Map key -> Function URL (rong neu khong enable).
- `output "http_api_endpoint"`: Endpoint API Gateway (null neu disable).
