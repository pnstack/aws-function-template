
resource "aws_lambda_function" "this" {
  for_each = var.functions

  function_name = "${var.project_name}-${each.key}"
  role          = aws_iam_role.lambda_exec[each.key].arn
  runtime       = each.value.runtime
  handler       = each.value.handler
  architectures = [each.value.architecture]
  timeout       = each.value.timeout
  memory_size   = each.value.memory_size

  filename         = each.value.lambda_zip_path
  source_code_hash = filebase64sha256(each.value.lambda_zip_path)

  environment {
    variables = each.value.env_vars
  }
}
